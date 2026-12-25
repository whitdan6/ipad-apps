#import "KCWebServer.h"
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <ifaddrs.h>
#include <unistd.h>
#include <string.h>

@interface KCWebServer ()
@property (nonatomic, assign) int listenFD;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, strong) dispatch_queue_t serverQueue;
@end

@implementation KCWebServer

- (instancetype)initWithPort:(uint16_t)port {
    self = [super init];
    if (self) {
        _port = port;
        _listenFD = -1;
        _serverQueue = dispatch_queue_create("com.whiting.kidchess.web", DISPATCH_QUEUE_CONCURRENT);
    }
    return self;
}

- (BOOL)isRunning {
    return _running;
}

- (void)dealloc {
    [self stop];
}

+ (NSString *)localIPAddress {
    NSString *wifiIP = nil;
    NSString *hotspotIP = nil;
    NSString *fallbackIP = nil;

    struct ifaddrs *interfaces = NULL;
    if (getifaddrs(&interfaces) == 0) {
        for (struct ifaddrs *temp = interfaces; temp != NULL; temp = temp->ifa_next) {
            if (!temp->ifa_addr || temp->ifa_addr->sa_family != AF_INET) continue;
            NSString *name = [NSString stringWithUTF8String:temp->ifa_name];
            if ([name isEqualToString:@"lo0"]) continue;
            struct sockaddr_in *addr = (struct sockaddr_in *)temp->ifa_addr;
            char buf[INET_ADDRSTRLEN];
            if (!inet_ntop(AF_INET, &addr->sin_addr, buf, sizeof(buf))) continue;
            NSString *ip = [NSString stringWithUTF8String:buf];
            if ([ip hasPrefix:@"127."] || [ip hasPrefix:@"169.254."]) continue;
            if ([name isEqualToString:@"en0"]) {
                wifiIP = ip;
            } else if ([name hasPrefix:@"bridge"]) {
                hotspotIP = ip;
            } else if (!fallbackIP) {
                fallbackIP = ip;
            }
        }
        freeifaddrs(interfaces);
    }
    if (wifiIP) return wifiIP;
    if (hotspotIP) return hotspotIP;
    return fallbackIP;
}

- (BOOL)start {
    if (_running) return YES;

    int fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) return NO;

    int yes = 1;
    setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof(yes));

    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_len = sizeof(addr);
    addr.sin_family = AF_INET;
    addr.sin_port = htons(_port);
    addr.sin_addr.s_addr = htonl(INADDR_ANY);

    if (bind(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        close(fd);
        return NO;
    }
    if (listen(fd, 16) < 0) {
        close(fd);
        return NO;
    }

    _listenFD = fd;
    _running = YES;

    __weak typeof(self) weakSelf = self;
    dispatch_async(_serverQueue, ^{
        while (weakSelf && weakSelf.running) {
            struct sockaddr_in clientAddr;
            socklen_t clientLen = sizeof(clientAddr);
            int clientFD = accept(fd, (struct sockaddr *)&clientAddr, &clientLen);
            if (clientFD < 0) {
                if (!weakSelf || !weakSelf.running) break;
                continue;
            }
            dispatch_async(weakSelf.serverQueue, ^{
                [weakSelf handleClient:clientFD];
            });
        }
    });
    return YES;
}

- (void)stop {
    _running = NO;
    if (_listenFD >= 0) {
        shutdown(_listenFD, SHUT_RDWR);
        close(_listenFD);
        _listenFD = -1;
    }
}

- (void)sendResponseFD:(int)fd status:(NSString *)status contentType:(NSString *)ctype body:(NSData *)body {
    NSString *header = [NSString stringWithFormat:
                        @"HTTP/1.1 %@\r\nContent-Type: %@\r\nContent-Length: %lu\r\nCache-Control: no-cache\r\nConnection: close\r\nAccess-Control-Allow-Origin: *\r\n\r\n",
                        status, ctype, (unsigned long)body.length];
    NSData *hdrData = [header dataUsingEncoding:NSUTF8StringEncoding];
    send(fd, hdrData.bytes, hdrData.length, 0);
    if (body.length > 0) {
        NSUInteger sent = 0;
        const uint8_t *bytes = body.bytes;
        while (sent < body.length) {
            ssize_t n = send(fd, bytes + sent, body.length - sent, 0);
            if (n <= 0) break;
            sent += (NSUInteger)n;
        }
    }
}

- (void)sendJSONFD:(int)fd dict:(NSDictionary *)dict {
    NSData *json = [NSJSONSerialization dataWithJSONObject:(dict ?: @{}) options:0 error:nil];
    [self sendResponseFD:fd status:@"200 OK" contentType:@"application/json" body:(json ?: [@"{\"ok\":false}" dataUsingEncoding:NSUTF8StringEncoding])];
}

- (NSString *)queryValue:(NSString *)query key:(NSString *)key {
    if (!query.length) return nil;
    NSArray *parts = [query componentsSeparatedByString:@"&"];
    for (NSString *p in parts) {
        NSRange eq = [p rangeOfString:@"="];
        if (eq.location == NSNotFound) continue;
        NSString *k = [p substringToIndex:eq.location];
        if ([k isEqualToString:key]) {
            NSString *v = [p substringFromIndex:eq.location + 1];
            v = [v stringByReplacingOccurrencesOfString:@"+" withString:@" "];
            return [v stringByRemovingPercentEncoding];
        }
    }
    return nil;
}

- (NSString *)cleanClientId:(NSString *)clientId {
    if (clientId.length > 40) clientId = [clientId substringToIndex:40];
    return clientId ?: @"";
}

- (NSString *)cleanName:(NSString *)name {
    if (!name.length) name = @"Phone Player";
    if (name.length > 24) name = [name substringToIndex:24];
    return name;
}

- (BOOL)isSafeSquare:(NSString *)sq {
    if (sq.length != 2) return NO;
    unichar f = [sq characterAtIndex:0];
    unichar r = [sq characterAtIndex:1];
    return (f >= 'a' && f <= 'h' && r >= '1' && r <= '8');
}

- (BOOL)isSafeUCI:(NSString *)uci {
    if (uci.length != 4 && uci.length != 5) return NO;
    if (![self isSafeSquare:[uci substringToIndex:2]]) return NO;
    if (![self isSafeSquare:[uci substringWithRange:NSMakeRange(2, 2)]]) return NO;
    if (uci.length == 5) {
        unichar p = [[uci lowercaseString] characterAtIndex:4];
        if (p != 'q' && p != 'r' && p != 'b' && p != 'n') return NO;
    }
    return YES;
}

- (void)handleClient:(int)fd {
    char buf[4096];
    ssize_t n = recv(fd, buf, sizeof(buf) - 1, 0);
    if (n <= 0) {
        close(fd);
        return;
    }
    buf[n] = '\0';
    NSString *req = [NSString stringWithUTF8String:buf];
    NSString *firstLine = [[req componentsSeparatedByString:@"\r\n"] firstObject];
    NSArray *tokens = [firstLine componentsSeparatedByString:@" "];
    if (tokens.count < 2) {
        close(fd);
        return;
    }
    NSString *fullPath = tokens[1];
    NSString *path = fullPath;
    NSString *query = nil;
    NSRange q = [fullPath rangeOfString:@"?"];
    if (q.location != NSNotFound) {
        path = [fullPath substringToIndex:q.location];
        query = [fullPath substringFromIndex:q.location + 1];
    }

    if ([path isEqualToString:@"/"] || [path isEqualToString:@"/index.html"]) {
        NSData *html = [[self webPlayerHTML] dataUsingEncoding:NSUTF8StringEncoding];
        [self sendResponseFD:fd status:@"200 OK" contentType:@"text/html; charset=utf-8" body:html];
    } else if ([path isEqualToString:@"/api/state"]) {
        NSString *clientId = [self cleanClientId:[self queryValue:query key:@"id"]];
        NSDictionary *state = self.delegate ? [self.delegate webServerCurrentStateForClient:clientId] : @{};
        [self sendJSONFD:fd dict:state];
    } else if ([path isEqualToString:@"/api/join"]) {
        NSString *name = [self cleanName:[self queryValue:query key:@"name"]];
        NSString *clientId = [self cleanClientId:[self queryValue:query key:@"id"]];
        NSDictionary *asg = @{@"ok": @NO, @"error": @"Host is not ready."};
        if (self.delegate) {
            NSDictionary *assigned = [self.delegate webServerJoinName:name clientId:clientId];
            if ([assigned isKindOfClass:[NSDictionary class]]) asg = assigned;
        }
        [self sendJSONFD:fd dict:asg];
    } else if ([path isEqualToString:@"/api/legal"]) {
        NSString *fromSq = [[self queryValue:query key:@"from"] lowercaseString];
        NSString *clientId = [self cleanClientId:[self queryValue:query key:@"id"]];
        NSDictionary *out = @{@"ok": @NO, @"dests": @[]};
        if ([self isSafeSquare:fromSq] && self.delegate) {
            NSDictionary *legal = [self.delegate webServerLegalFrom:fromSq clientId:clientId];
            if ([legal isKindOfClass:[NSDictionary class]]) out = legal;
        }
        [self sendJSONFD:fd dict:out];
    } else if ([path isEqualToString:@"/api/move"]) {
        NSString *uci = [[self queryValue:query key:@"uci"] lowercaseString];
        NSString *clientId = [self cleanClientId:[self queryValue:query key:@"id"]];
        NSDictionary *out = @{@"ok": @NO, @"error": @"Bad move."};
        if ([self isSafeUCI:uci] && self.delegate) {
            NSDictionary *moved = [self.delegate webServerMoveUCI:uci clientId:clientId];
            if ([moved isKindOfClass:[NSDictionary class]]) out = moved;
        }
        [self sendJSONFD:fd dict:out];
    } else if ([path isEqualToString:@"/api/resign"]) {
        NSString *clientId = [self cleanClientId:[self queryValue:query key:@"id"]];
        NSDictionary *out = @{@"ok": @NO};
        if (self.delegate) {
            NSDictionary *res = [self.delegate webServerResignClientId:clientId];
            if ([res isKindOfClass:[NSDictionary class]]) out = res;
        }
        [self sendJSONFD:fd dict:out];
    } else {
        [self sendResponseFD:fd status:@"404 Not Found" contentType:@"text/plain" body:[@"Not found" dataUsingEncoding:NSUTF8StringEncoding]];
    }
    close(fd);
}

- (NSString *)webPlayerHTML {
    return @"<!DOCTYPE html>\n"
    "<html lang='en'>\n"
    "<head>\n"
    "<meta charset='utf-8'>\n"
    "<meta name='viewport' content='width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no'>\n"
    "<title>KidChess</title>\n"
    "<style>\n"
    "*{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}\n"
    "body{margin:0;padding:10px;font-family:-apple-system,Helvetica,Arial,sans-serif;background:#f2f5fb;color:#1c2433;text-align:center;}\n"
    ".top{background:#24467f;color:#fff;border-radius:12px;padding:10px;margin-bottom:8px;}\n"
    ".top h1{margin:0;font-size:22px;}\n"
    ".sub{font-size:13px;opacity:.92;margin-top:3px;}\n"
    ".status{background:#fff;border:2px solid #24467f;border-radius:10px;padding:8px;font-weight:700;margin:8px auto;max-width:420px;}\n"
    ".board{width:100%;max-width:420px;margin:0 auto;border-collapse:collapse;border:4px solid #243044;}\n"
    ".board td{width:12.5%;height:46px;text-align:center;vertical-align:middle;font-size:32px;line-height:46px;cursor:pointer;user-select:none;}\n"
    ".light{background:#f0d9b5;}\n"
    ".dark{background:#b58863;}\n"
    ".sel{background:#f6f669;}\n"
    ".dest{box-shadow:inset 0 0 0 4px #2f8f46;}\n"
    ".last{background:#cddc39;}\n"
    ".rowbtns{margin:10px auto;max-width:420px;}\n"
    ".btn{border:0;background:#24467f;color:#fff;border-radius:10px;padding:10px 14px;font-size:16px;font-weight:700;margin:4px;}\n"
    ".btn.red{background:#b33a3a;}\n"
    ".btn:disabled{opacity:.45;}\n"
    ".promo{display:none;margin:8px auto;max-width:420px;background:#fff;border-radius:10px;padding:8px;}\n"
    "</style>\n"
    "</head>\n"
    "<body>\n"
    "<div class='top'>\n"
    "  <h1>KidChess</h1>\n"
    "  <div class='sub' id='gid'>Connecting to the iPad host...</div>\n"
    "</div>\n"
    "<div class='status' id='status'>Waiting for the host...</div>\n"
    "<table class='board' id='board'></table>\n"
    "<div class='promo' id='promo'>Promote pawn to:<br>\n"
    "  <button class='btn' onclick='pickPromo(\"q\")'>Queen</button>\n"
    "  <button class='btn' onclick='pickPromo(\"r\")'>Rook</button>\n"
    "  <button class='btn' onclick='pickPromo(\"b\")'>Bishop</button>\n"
    "  <button class='btn' onclick='pickPromo(\"n\")'>Knight</button>\n"
    "</div>\n"
    "<div class='rowbtns'>\n"
    "  <button class='btn red' id='resignBtn' onclick='resignGame()'>Resign</button>\n"
    "</div>\n"
    "<script>\n"
    "var state=null, selected=null, dests=[], lastFrom='', lastTo='', pendingPromo=null;\n"
    "var PIECES={K:'\\u2654',Q:'\\u2655',R:'\\u2656',B:'\\u2657',N:'\\u2658',P:'\\u2659',k:'\\u265A',q:'\\u265B',r:'\\u265C',b:'\\u265D',n:'\\u265E',p:'\\u265F'};\n"
    "function xhrGet(url,cb){var x=new XMLHttpRequest();x.open('GET',url,true);x.onreadystatechange=function(){if(x.readyState===4){if(x.status===200&&cb)cb(x.responseText);}};x.send();}\n"
    "function clientId(){\n"
    "  var id=null;try{id=localStorage.getItem('kidchessId');}catch(e){}\n"
    "  if(!id){id='w'+String(Math.floor(Math.random()*1000000000));try{localStorage.setItem('kidchessId',id);}catch(e2){}}\n"
    "  return id;\n"
    "}\n"
    "function fenBoard(fen){\n"
    "  var rows=(fen||'8/8/8/8/8/8/8/8').split(' ')[0].split('/');\n"
    "  var b=[],r,i,ch,n,k;\n"
    "  for(r=0;r<8;r++){\n"
    "    var row=[]; var s=rows[r]||'8';\n"
    "    for(i=0;i<s.length;i++){\n"
    "      ch=s.charAt(i);\n"
    "      if(ch>='1'&&ch<='8'){n=parseInt(ch,10);for(k=0;k<n;k++)row.push('');}\n"
    "      else row.push(ch);\n"
    "    }\n"
    "    while(row.length<8)row.push('');\n"
    "    b.push(row);\n"
    "  }\n"
    "  return b;\n"
    "}\n"
    "function alg(file,rank){return String.fromCharCode(97+file)+String(rank);}\n"
    "function squareAt(viewR,viewC){\n"
    "  var black=(state&&state.guestColor==='b');\n"
    "  var file=black?(7-viewC):viewC;\n"
    "  var rank=black?(viewR+1):(8-viewR);\n"
    "  return alg(file,rank);\n"
    "}\n"
    "function pieceAt(board,sq){\n"
    "  var file=sq.charCodeAt(0)-97;\n"
    "  var rank=parseInt(sq.charAt(1),10);\n"
    "  return board[8-rank][file]||'';\n"
    "}\n"
    "function isMine(p){\n"
    "  if(!p||!state)return false;\n"
    "  if(state.guestColor==='w')return p===p.toUpperCase();\n"
    "  return p===p.toLowerCase()&&p!==p.toUpperCase();\n"
    "}\n"
    "function inList(arr,v){var i;for(i=0;i<(arr?arr.length:0);i++){if(arr[i]===v)return true;}return false;}\n"
    "function render(){\n"
    "  if(!state)return;\n"
    "  var board=fenBoard(state.fen);\n"
    "  var html='',vr,vc,sq,p,cls;\n"
    "  for(vr=0;vr<8;vr++){\n"
    "    html+='<tr>';\n"
    "    for(vc=0;vc<8;vc++){\n"
    "      sq=squareAt(vr,vc);\n"
    "      p=pieceAt(board,sq);\n"
    "      cls=((vr+vc)%2===0)?'light':'dark';\n"
    "      if(sq===lastFrom||sq===lastTo)cls+=' last';\n"
    "      if(sq===selected)cls+=' sel';\n"
    "      if(inList(dests,sq))cls+=' dest';\n"
    "      html+='<td class=\"'+cls+'\" onclick=\"tapSq(\\''+sq+'\\')\">'+(PIECES[p]||'')+'</td>';\n"
    "    }\n"
    "    html+='</tr>';\n"
    "  }\n"
    "  document.getElementById('board').innerHTML=html;\n"
    "  document.getElementById('status').innerHTML=state.message||'';\n"
    "  document.getElementById('gid').innerHTML=state.gameId?('Game #'+state.gameId+'  •  You are '+(state.guestColor==='w'?'White':'Black')):'KidChess';\n"
    "  document.getElementById('resignBtn').disabled=!(state.canPlay&&state.status==='playing');\n"
    "}\n"
    "function applyState(s){\n"
    "  state=s||{};\n"
    "  if(s.lastMove&&s.lastMove.length>=4){lastFrom=s.lastMove.substring(0,2);lastTo=s.lastMove.substring(2,4);}\n"
    "  if(!s.yourTurn){selected=null;dests=[];}\n"
    "  render();\n"
    "}\n"
    "function joinHost(){\n"
    "  xhrGet('/api/join?name='+encodeURIComponent('Phone Player')+'&id='+encodeURIComponent(clientId()),function(txt){\n"
    "    try{applyState(JSON.parse(txt));}catch(e){}\n"
    "    poll();\n"
    "  });\n"
    "}\n"
    "function poll(){\n"
    "  xhrGet('/api/state?id='+encodeURIComponent(clientId()),function(txt){\n"
    "    try{applyState(JSON.parse(txt));}catch(e){}\n"
    "  });\n"
    "}\n"
    "function tapSq(sq){\n"
    "  if(!state||!state.canPlay||!state.yourTurn||state.status!=='playing')return;\n"
    "  var board=fenBoard(state.fen);\n"
    "  var p=pieceAt(board,sq);\n"
    "  if(selected&&inList(dests,sq)){\n"
    "    var from=selected;\n"
    "    var promoNeed=false;\n"
    "    var piece=pieceAt(board,from);\n"
    "    if((piece==='P'&&sq.charAt(1)==='8')||(piece==='p'&&sq.charAt(1)==='1'))promoNeed=true;\n"
    "    if(promoNeed){pendingPromo={from:from,to:sq};document.getElementById('promo').style.display='block';return;}\n"
    "    sendMove(from+sq);\n"
    "    return;\n"
    "  }\n"
    "  if(isMine(p)){\n"
    "    selected=sq;dests=[];render();\n"
    "    xhrGet('/api/legal?from='+encodeURIComponent(sq)+'&id='+encodeURIComponent(clientId()),function(txt){\n"
    "      try{var j=JSON.parse(txt);dests=j.dests||[];render();}catch(e){}\n"
    "    });\n"
    "    return;\n"
    "  }\n"
    "  selected=null;dests=[];render();\n"
    "}\n"
    "function pickPromo(ch){\n"
    "  document.getElementById('promo').style.display='none';\n"
    "  if(!pendingPromo)return;\n"
    "  sendMove(pendingPromo.from+pendingPromo.to+ch);\n"
    "  pendingPromo=null;\n"
    "}\n"
    "function sendMove(uci){\n"
    "  selected=null;dests=[];\n"
    "  xhrGet('/api/move?uci='+encodeURIComponent(uci)+'&id='+encodeURIComponent(clientId()),function(txt){\n"
    "    try{applyState(JSON.parse(txt));}catch(e){poll();}\n"
    "  });\n"
    "}\n"
    "function resignGame(){\n"
    "  if(!state||!state.canPlay)return;\n"
    "  if(!confirm('Resign this game?'))return;\n"
    "  xhrGet('/api/resign?id='+encodeURIComponent(clientId()),function(txt){\n"
    "    try{applyState(JSON.parse(txt));}catch(e){poll();}\n"
    "  });\n"
    "}\n"
    "joinHost();\n"
    "setInterval(poll,1200);\n"
    "</script>\n"
    "</body></html>";
}

@end
