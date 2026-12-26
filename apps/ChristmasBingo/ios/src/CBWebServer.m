#import "CBWebServer.h"
#import "CBData.h"
#import "CBPhotos.h"
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <ifaddrs.h>
#include <unistd.h>
#include <string.h>

@interface CBWebServer ()
@property (nonatomic, assign) int listenFD;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, strong) dispatch_queue_t serverQueue;
@end

@implementation CBWebServer

- (instancetype)initWithPort:(uint16_t)port {
    self = [super init];
    if (self) {
        _port = port;
        _listenFD = -1;
        _serverQueue = dispatch_queue_create("com.whiting.christmasbingo.web", DISPATCH_QUEUE_CONCURRENT);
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

- (BOOL)isSafeSlug:(NSString *)slug {
    if (slug.length == 0 || slug.length > 48) return NO;
    NSCharacterSet *allowed = [NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyz0123456789_"];
    return ([slug stringByTrimmingCharactersInSet:allowed].length == 0);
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
    } else if ([path hasPrefix:@"/img/"]) {
        NSString *name = [path substringFromIndex:5];
        NSString *slug = [[name stringByDeletingPathExtension] lowercaseString];
        if ([self isSafeSlug:slug]) {
            if ([CBData slugIsKidPhoto:slug]) {
                NSData *jpg = [CBPhotos servedPhotoDataForSlug:slug];
                if (jpg) {
                    [self sendResponseFD:fd status:@"200 OK" contentType:@"image/jpeg" body:jpg];
                } else {
                    [self sendResponseFD:fd status:@"404 Not Found" contentType:@"text/plain" body:[@"Not found" dataUsingEncoding:NSUTF8StringEncoding]];
                }
            } else {
                NSString *filePath = [[NSBundle mainBundle] pathForResource:slug ofType:@"png"];
                NSData *png = filePath ? [NSData dataWithContentsOfFile:filePath] : nil;
                if (png) {
                    [self sendResponseFD:fd status:@"200 OK" contentType:@"image/png" body:png];
                } else {
                    [self sendResponseFD:fd status:@"404 Not Found" contentType:@"text/plain" body:[@"Not found" dataUsingEncoding:NSUTF8StringEncoding]];
                }
            }
        } else {
            [self sendResponseFD:fd status:@"400 Bad Request" contentType:@"text/plain" body:[@"Bad slug" dataUsingEncoding:NSUTF8StringEncoding]];
        }
    } else if ([path isEqualToString:@"/api/state"]) {
        NSDictionary *state = self.delegate ? [self.delegate webServerCurrentState] : @{};
        NSData *json = [NSJSONSerialization dataWithJSONObject:state options:0 error:nil];
        [self sendResponseFD:fd status:@"200 OK" contentType:@"application/json" body:(json ?: [NSData data])];
    } else if ([path isEqualToString:@"/api/decks"]) {
        NSDictionary *decks = [CBData allDeckPayloadsForWeb];
        NSData *json = [NSJSONSerialization dataWithJSONObject:decks options:0 error:nil];
        [self sendResponseFD:fd status:@"200 OK" contentType:@"application/json" body:(json ?: [NSData data])];
    } else if ([path isEqualToString:@"/api/join"]) {
        NSString *name = [self queryValue:query key:@"name"];
        if (!name.length) name = @"Web Player";
        if (name.length > 24) name = [name substringToIndex:24];
        NSString *clientId = [self queryValue:query key:@"id"];
        if (clientId.length > 40) clientId = [clientId substringToIndex:40];
        NSDictionary *asg = @{@"ok": @YES};
        if (self.delegate) {
            NSDictionary *assigned = [self.delegate webServerAssignPlayer:name clientId:clientId];
            if ([assigned isKindOfClass:[NSDictionary class]]) asg = assigned;
        }
        NSMutableDictionary *body = [asg mutableCopy];
        body[@"ok"] = @YES;
        NSData *json = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
        [self sendResponseFD:fd status:@"200 OK" contentType:@"application/json" body:(json ?: [@"{\"ok\":true}" dataUsingEncoding:NSUTF8StringEncoding])];
    } else if ([path isEqualToString:@"/api/bingo"]) {
        NSString *name = [self queryValue:query key:@"name"];
        if (!name.length) name = @"Web Player";
        if (name.length > 24) name = [name substringToIndex:24];
        NSInteger cardNum = [[self queryValue:query key:@"card"] integerValue];
        if (self.delegate) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.delegate webServerPlayerCalledBingo:name cardNumber:cardNum];
            });
        }
        [self sendResponseFD:fd status:@"200 OK" contentType:@"application/json" body:[@"{\"ok\":true}" dataUsingEncoding:NSUTF8StringEncoding]];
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
    "<title>Bingo</title>\n"
    "<style>\n"
    "*{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}\n"
    "body{margin:0;padding:8px;font-family:-apple-system,Helvetica,Arial,sans-serif;background:#f7f4ef;color:#111;text-align:center;}\n"
    ".top{background:#295cb3;color:#fff;border-radius:10px;padding:8px 10px;margin-bottom:8px;}\n"
    ".top h1{margin:0;font-size:20px;letter-spacing:1px;}\n"
    ".sub{font-size:12px;opacity:.92;margin-top:2px;}\n"
    ".row{display:flex;flex-wrap:wrap;justify-content:center;align-items:center;gap:6px;margin:6px 0;}\n"
    ".btn{border:2px solid #222;background:#fff;color:#111;border-radius:8px;padding:6px 10px;font-size:13px;font-weight:700;cursor:pointer;}\n"
    ".btn.active{background:#1b6e39;color:#fff;border-color:#1b6e39;}\n"
    ".btn.red{background:#b8212b;color:#fff;border-color:#8d1820;}\n"
    ".called{background:#fff;border:2px solid #1b6e39;border-radius:8px;padding:5px 10px;font-size:13px;font-weight:700;color:#1b6e39;margin-bottom:6px;}\n"
    ".board-wrap{max-width:540px;margin:0 auto;background:#fff;border:3px solid #111;border-radius:8px;overflow:hidden;}\n"
    ".letters,.grid{display:table;width:100%;table-layout:fixed;border-collapse:collapse;}\n"
    ".letters .cell{display:table-cell;font-size:20px;font-weight:900;padding:5px 0;background:#111;color:#fff;border-right:2px solid #fff;}\n"
    ".letters .cell:last-child{border-right:none;}\n"
    ".grid-row{display:table-row;}\n"
    ".sq{display:table-cell;position:relative;border:1.5px solid #111;vertical-align:middle;padding:3px 2px;cursor:pointer;background:#fff;height:78px;}\n"
    ".sq.win{background:#fff4b8;}\n"
    ".sq.wait{opacity:.55;}\n"
    ".sq img{width:54px;height:54px;object-fit:contain;display:block;margin:0 auto;pointer-events:none;}\n"
    ".sq .lbl{font-size:9px;font-weight:700;line-height:1.05;margin-top:2px;word-wrap:break-word;pointer-events:none;}\n"
    ".stamp{position:absolute;top:50%;left:50%;width:58px;height:58px;margin-left:-29px;margin-top:-30px;pointer-events:none;}\n"
    ".stamps{margin-top:8px;}\n"
    ".swatch{width:38px;height:38px;border-radius:50%;border:3px solid #ccc;font-size:18px;font-weight:900;line-height:32px;background:#fff;cursor:pointer;padding:0;}\n"
    ".swatch.sel{border-color:#111;transform:scale(1.1);}\n"
    ".bingo-bar{display:none;margin:8px auto;max-width:540px;background:#e8a900;color:#111;border:3px solid #111;border-radius:10px;padding:8px;font-weight:900;font-size:16px;}\n"
    "input.name{border:2px solid #999;border-radius:6px;padding:5px 8px;font-size:13px;width:130px;font-weight:700;}\n"
    "#drawflash{display:none;position:fixed;top:0;left:0;right:0;bottom:0;background:rgba(10,10,10,.62);z-index:20;}\n"
    "#drawcard{position:absolute;top:18%;left:8%;right:8%;background:#fff;border:5px solid #111;border-radius:16px;padding:16px 10px 14px;}\n"
    "#drawcard img{width:180px;height:180px;object-fit:contain;display:block;margin:0 auto;}\n"
    "#drawname{margin-top:10px;font-size:22px;font-weight:900;}\n"
    "</style>\n"
    "</head>\n"
    "<body>\n"
    "<div class='top'>\n"
    "  <h1 id='title'>BINGO</h1>\n"
    "  <div class='sub'>Tap FREE SPACE anytime. Other squares after the host calls them.</div>\n"
    "</div>\n"
    "<div class='row'>\n"
    "  <input class='name' id='pname' placeholder='Your name' maxlength='20'>\n"
    "  <button class='btn' onclick='joinName()'>Join</button>\n"
    "  <button class='btn' id='prevbtn' onclick='prevCard()'>&larr;</button>\n"
    "  <span id='cardlbl' style='font-weight:900;font-size:14px;'>Card #1</span>\n"
    "  <button class='btn' id='nextbtn' onclick='nextCard()'>&rarr;</button>\n"
    "  <button class='btn' id='shufbtn' onclick='shuffleCard()'>Shuffle</button>\n"
    "  <button class='btn' onclick='clearStamps()'>Clear</button>\n"
    "</div>\n"
    "<div class='called' id='called'>Waiting for host to draw a card...</div>\n"
    "<div id='drawflash'><div id='drawcard'><img id='drawimg' alt=''><div id='drawname'></div></div></div>\n"
    "<div class='row'><button class='btn red' onclick='sendBingo()'>Call BINGO!</button></div>\n"
    "<div class='board-wrap'>\n"
    "  <div class='letters'><div class='cell'>B</div><div class='cell'>I</div><div class='cell'>N</div><div class='cell'>G</div><div class='cell'>O</div></div>\n"
    "  <div class='grid' id='grid'></div>\n"
    "</div>\n"
    "<div class='row stamps' id='stamps'></div>\n"
    "<script>\n"
    "var decks=null, deckKey='christmas', cardIdx=0, board=[], stamps={}, winSet={}, curStamp=1, lastRound=0, lastPhotoRev=0;\n"
    "var called={}, hostCalls=true, lastCalledCount=-1, flashTimer=null, joined=false, assignedCard=0;\n"
    "var stampDefs=[\n"
    "  {id:1,lbl:'&#9733;',col:'#dc262e',name:'Red Star'},\n"
    "  {id:2,lbl:'&#9679;',col:'#1f9440',name:'Green'},\n"
    "  {id:3,lbl:'&#9733;',col:'#e5ad0f',name:'Gold Star'},\n"
    "  {id:4,lbl:'&#9829;',col:'#2473d9',name:'Blue Heart'},\n"
    "  {id:5,lbl:'&#9679;',col:'#8c38bf',name:'Purple'},\n"
    "  {id:6,lbl:'&#10005;',col:'#444',name:'Erase'}\n"
    "];\n"
    "function xhrGet(url,cb){var x=new XMLHttpRequest();x.open('GET',url,true);x.onreadystatechange=function(){if(x.readyState===4&&x.status===200&&cb)cb(x.responseText);};x.send();}\n"
    "function stampSVG(id){\n"
    "  if(id===1)return '<svg class=\"stamp\" viewBox=\"0 0 100 100\"><polygon points=\"50,6 63,36 96,38 71,59 79,92 50,74 21,92 29,59 4,38 37,36\" fill=\"rgba(220,38,46,0.58)\" stroke=\"#991b1b\" stroke-width=\"4\"/></svg>';\n"
    "  if(id===2)return '<svg class=\"stamp\" viewBox=\"0 0 100 100\"><circle cx=\"50\" cy=\"50\" r=\"40\" fill=\"rgba(31,148,64,0.52)\" stroke=\"#14632b\" stroke-width=\"5\"/></svg>';\n"
    "  if(id===3)return '<svg class=\"stamp\" viewBox=\"0 0 100 100\"><polygon points=\"50,6 63,36 96,38 71,59 79,92 50,74 21,92 29,59 4,38 37,36\" fill=\"rgba(242,178,20,0.62)\" stroke=\"#a16207\" stroke-width=\"4\"/></svg>';\n"
    "  if(id===4)return '<svg class=\"stamp\" viewBox=\"0 0 100 100\"><path d=\"M50,86 C15,62 8,24 30,16 C41,12 50,24 50,24 C50,24 59,12 70,16 C92,24 85,62 50,86 Z\" fill=\"rgba(36,115,217,0.56)\" stroke=\"#1e40af\" stroke-width=\"4\"/></svg>';\n"
    "  if(id===5)return '<svg class=\"stamp\" viewBox=\"0 0 100 100\"><circle cx=\"50\" cy=\"50\" r=\"40\" fill=\"rgba(140,56,191,0.52)\" stroke=\"#6b21a8\" stroke-width=\"5\"/></svg>';\n"
    "  return '';\n"
    "}\n"
    "function renderStamps(){\n"
    "  var h='';for(var i=0;i<stampDefs.length;i++){var d=stampDefs[i];\n"
    "    h+='<button class=\"swatch'+(curStamp===d.id?' sel':'')+'\" style=\"color:'+d.col+'\" title=\"'+d.name+'\" onclick=\"pickStamp('+d.id+')\">'+d.lbl+'</button>';\n"
    "  }document.getElementById('stamps').innerHTML=h;\n"
    "}\n"
    "function pickStamp(id){curStamp=id;renderStamps();}\n"
    "function clientId(){\n"
    "  var id=null;try{id=localStorage.getItem('bingoId');}catch(e){}\n"
    "  if(!id){id='w'+String(Math.floor(Math.random()*1000000000));try{localStorage.setItem('bingoId',id);}catch(e2){}}\n"
    "  return id;\n"
    "}\n"
    "function lockCardButtons(on){\n"
    "  var ids=['prevbtn','nextbtn','shufbtn'];\n"
    "  for(var i=0;i<ids.length;i++){var b=document.getElementById(ids[i]);if(b)b.disabled=!!on;}\n"
    "}\n"
    "function applyAssigned(a,clearMarks){\n"
    "  if(!a||!a.slugs||a.slugs.length<24)return;\n"
    "  var next=a.card||1;\n"
    "  var same=(joined&&assignedCard===next&&board&&board.join(',')===a.slugs.join(','));\n"
    "  assignedCard=next;cardIdx=next-1;board=a.slugs.slice(0,24);joined=true;lockCardButtons(true);\n"
    "  if(clearMarks||!same)stamps={};\n"
    "  document.getElementById('cardlbl').innerHTML='Card #'+next;\n"
    "  if(decks&&decks[deckKey])document.getElementById('title').innerHTML=decks[deckKey].title;\n"
    "  renderBoard();\n"
    "}\n"
    "function loadCard(idx){\n"
    "  if(!decks||joined)return;cardIdx=idx;board=decks[deckKey].cards[idx].slice(0);stamps={};\n"
    "  document.getElementById('cardlbl').innerHTML='Card #'+(idx+1);\n"
    "  document.getElementById('title').innerHTML=decks[deckKey].title;\n"
    "  renderBoard();\n"
    "}\n"
    "function prevCard(){if(!joined)loadCard((cardIdx+9)%10);}\n"
    "function nextCard(){if(!joined)loadCard((cardIdx+1)%10);}\n"
    "function shuffleArr(a){\n"
    "  for(var i=a.length-1;i>0;i--){var j=Math.floor(Math.random()*(i+1));var t=a[i];a[i]=a[j];a[j]=t;}\n"
    "  return a;\n"
    "}\n"
    "function buildCard(payload){\n"
    "  var card=[], used={}, i;\n"
    "  function add(s){if(!s||used[s])return;used[s]=1;card.push(s);}\n"
    "  var req=payload.required||[];\n"
    "  for(i=0;i<req.length;i++)add(req[i]);\n"
    "  var dinos=payload.dinos||[], unis=payload.unicorns||[];\n"
    "  if(dinos.length)add(dinos[Math.floor(Math.random()*dinos.length)]);\n"
    "  if(unis.length)add(unis[Math.floor(Math.random()*unis.length)]);\n"
    "  var photos=shuffleArr((payload.photos||[]).slice(0));\n"
    "  var want=Math.min(photos.length, payload.photoWanted||0);\n"
    "  for(i=0;i<want;i++)add(photos[i]);\n"
    "  var pool=shuffleArr((payload.slugs||[]).slice(0));\n"
    "  for(i=0;i<pool.length && card.length<24;i++)add(pool[i]);\n"
    "  return shuffleArr(card).slice(0,24);\n"
    "}\n"
    "function shuffleCard(){\n"
    "  if(!decks||joined)return;\n"
    "  board=buildCard(decks[deckKey]);stamps={};document.getElementById('cardlbl').innerHTML='Shuffled';renderBoard();\n"
    "}\n"
    "function clearStamps(){stamps={};renderBoard();}\n"
    "function slugForPos(pos){\n"
    "  if(pos===12)return '';\n"
    "  var bi=pos<12?pos:pos-1;\n"
    "  return board[bi]||'';\n"
    "}\n"
    "function canMark(pos){\n"
    "  if(pos===12)return true;\n"
    "  if(!hostCalls)return true;\n"
    "  var slug=slugForPos(pos);\n"
    "  return !!(slug&&called[slug]);\n"
    "}\n"
    "function toggleSq(pos){\n"
    "  var erasing=(curStamp===6)||(stamps[pos]===curStamp);\n"
    "  if(!erasing&&!canMark(pos)){\n"
    "    document.getElementById('called').innerHTML='Wait until that picture is called.';\n"
    "    return;\n"
    "  }\n"
    "  if(curStamp===6){delete stamps[pos];}\n"
    "  else if(stamps[pos]===curStamp){delete stamps[pos];}\n"
    "  else{stamps[pos]=curStamp;}\n"
    "  renderBoard();\n"
    "}\n"
    "function cellIsCovered(pos){\n"
    "  if(pos===12)return true;\n"
    "  var slug=slugForPos(pos);\n"
    "  return !!(slug&&called[slug]);\n"
    "}\n"
    "function hasRealBingo(){\n"
    "  var lines=[[0,1,2,3,4],[5,6,7,8,9],[10,11,12,13,14],[15,16,17,18,19],[20,21,22,23,24],[0,5,10,15,20],[1,6,11,16,21],[2,7,12,17,22],[3,8,13,18,23],[4,9,14,19,24],[0,6,12,18,24],[4,8,12,16,20]];\n"
    "  for(var i=0;i<lines.length;i++){var L=lines[i],ok=true;\n"
    "    for(var k=0;k<5;k++){if(!cellIsCovered(L[k])){ok=false;break;}}\n"
    "    if(ok)return true;\n"
    "  }\n"
    "  return false;\n"
    "}\n"
    "function renderBoard(){\n"
    "  if(!decks)return;var lbls=decks[deckKey].labels,h='',bi=0;\n"
    "  for(var r=0;r<5;r++){h+='<div class=\"grid-row\">';\n"
    "    for(var c=0;c<5;c++){var pos=r*5+c;var wc='';\n"
    "      if(pos===12){var fst=stamps[pos]?stampSVG(stamps[pos]):'';h+='<div class=\"sq'+wc+'\" onclick=\"toggleSq(12)\"><svg style=\"width:48px;height:48px;display:block;margin:0 auto;\" viewBox=\"0 0 100 100\"><polygon points=\"50,8 63,36 94,39 71,60 77,90 50,74 23,90 29,60 6,39 37,36\" fill=\"none\" stroke=\"#111\" stroke-width=\"6\"/></svg><div class=\"lbl\">FREE SPACE</div>'+fst+'</div>';}\n"
    "      else{var slug=board[bi++];var st=stamps[pos]?stampSVG(stamps[pos]):'';var wait=canMark(pos)?'':' wait';\n"
    "        h+='<div class=\"sq'+wc+wait+'\" onclick=\"toggleSq('+pos+')\"><img src=\"/img/'+slug+'\" alt=\"\"><div class=\"lbl\">'+(lbls[slug]||slug)+'</div>'+st+'</div>';\n"
    "      }\n"
    "    }h+='</div>';\n"
    "  }document.getElementById('grid').innerHTML=h;\n"
    "}\n"
    "function joinName(){\n"
    "  var n=document.getElementById('pname').value||'Phone Player';\n"
    "  xhrGet('/api/join?name='+encodeURIComponent(n)+'&id='+encodeURIComponent(clientId()),function(txt){\n"
    "    try{applyAssigned(JSON.parse(txt),true);}catch(e){}\n"
    "  });\n"
    "}\n"
    "function sendBingo(){\n"
    "  if(!hasRealBingo()){alert('Sorry, that is not a Bingo yet.');return;}\n"
    "  var n=document.getElementById('pname').value||'Phone Player';\n"
    "  xhrGet('/api/bingo?name='+encodeURIComponent(n)+'&card='+(assignedCard||(cardIdx+1)));\n"
    "  alert('Bingo claim sent to the caller.');\n"
    "}\n"
    "function flashDraw(slug,label){\n"
    "  if(!slug)return;\n"
    "  document.getElementById('drawimg').src='/img/'+slug;\n"
    "  document.getElementById('drawname').innerHTML=label||slug;\n"
    "  document.getElementById('drawflash').style.display='block';\n"
    "  if(flashTimer)clearTimeout(flashTimer);\n"
    "  flashTimer=setTimeout(function(){document.getElementById('drawflash').style.display='none';},2200);\n"
    "}\n"
    "function poll(){\n"
    "  xhrGet('/api/state',function(txt){\n"
    "    try{var s=JSON.parse(txt);\n"
    "      if(s.deck&&decks&&s.deck!==deckKey){deckKey=s.deck;if(!joined)loadCard(cardIdx);}\n"
    "      if(s.photoRev&&s.photoRev!==lastPhotoRev){lastPhotoRev=s.photoRev;xhrGet('/api/decks',function(txt){decks=JSON.parse(txt);if(!joined)loadCard(cardIdx);else renderBoard();});}\n"
    "      var newRound=false;\n"
    "      if(s.round&&s.round!==lastRound){if(lastRound>0){stamps={};called={};lastCalledCount=0;document.getElementById('drawflash').style.display='none';newRound=true;}lastRound=s.round;}\n"
    "      if(joined&&s.assignments){var mine=s.assignments['web:'+clientId()];if(mine)applyAssigned(mine,newRound);}\n"
    "      called={};hostCalls=true;\n"
    "      if(s.calledSlugs){for(var ci=0;ci<s.calledSlugs.length;ci++){called[s.calledSlugs[ci]]=true;}}\n"
    "      var el=document.getElementById('called');\n"
    "      var pile=s.pileCount||36;\n"
    "      var count=s.calledCount||0;\n"
    "      if(s.lastLabel){el.innerHTML='Last Called: <b>'+s.lastLabel+'</b> ('+count+'/'+pile+')';}\n"
    "      else{el.innerHTML='Waiting for host to draw a card...';}\n"
    "      if(lastCalledCount>=0 && count>lastCalledCount && s.lastSlug){flashDraw(s.lastSlug,s.lastLabel);}\n"
    "      lastCalledCount=count;\n"
    "      renderBoard();\n"
    "    }catch(e){}\n"
    "  });\n"
    "}\n"
    "renderStamps();\n"
    "xhrGet('/api/decks',function(txt){decks=JSON.parse(txt);loadCard(0);joinName();poll();setInterval(poll,2000);});\n"
    "</script>\n"
    "</body></html>";
}

@end
