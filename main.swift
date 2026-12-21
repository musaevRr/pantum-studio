import AppKit
import WebKit
import ImageCaptureCore
import Quartz
import PDFKit
import Vision
import UniformTypeIdentifiers


private var english = UserDefaults.standard.object(forKey: "languageEnglish") as? Bool ?? !(Locale.preferredLanguages.first ?? "en").lowercased().hasPrefix("ru")
private let translations: [String:String] = [
  "Управление принтером": "Printer utility",
  "Обзор": "Overview",
  "Печать": "Print",
  "Сканирование": "Scan",
  "Распознавание": "Text recognition",
  "Панель принтера": "Printer settings",
  "Адрес принтера…": "Printer address…",
  "Мой принтер": "My printer",
  "Состояние и быстрые действия": "Status and quick actions",
  "Проверяем подключение…": "Checking connection…",
  "Тонер: —": "Toner: —",
  "Что вы хотите сделать?": "What would you like to do?",
  "PDF и изображения": "PDF and images",
  "Открыть сканер": "Open scanner",
  "Настройки": "Settings",
  "Панель устройства": "Printer settings",
  "Подготовьте файл для печати на Pantum": "Choose a file to print with your Pantum",
  "Перетащите файл сюда": "Drop a file here",
  "PDF, JPG, PNG и другие изображения": "PDF, JPG, PNG and other images",
  "Перетащите PDF или изображение для печати": "Drop a PDF or image to print",
  "Выбрать файл…": "Choose a file…",
  "Принтер выбирается в окне печати": "Choose your printer in the print dialog",
  "Автоматический поиск Pantum M6500W": "Finding your Pantum M6500W automatically",
  "Ищем сканер в сети…": "Looking for the scanner on your network…",
  "Захват изображений": "Image Capture",
  "Сканер не найден. Проверьте Wi‑Fi и включите принтер.": "Scanner not found. Check Wi-Fi and turn on the printer.",
  "Pantum M6500W найден. Подключаемся…": "Pantum M6500W found. Connecting…",
  "Pantum найден. Ожидаем подключения сканера…": "Pantum found. Waiting for the scanner to connect…",
  "Сканер отключился. Ищем его снова…": "Scanner disconnected. Looking for it again…",
  "Распознавание текста": "Text recognition",
  "Преобразуйте скан или PDF в редактируемый текст": "Turn a scan or PDF into editable text",
  "Сохранить текст…": "Save text…",
  "Выберите файл с текстом": "Choose a file with text",
  "Все функции встроенного сайта Pantum · локальное соединение": "Printer web interface · local connection",
  "Адрес принтера": "Printer address",
  "Введите IP-адрес принтера в вашей сети. Его можно найти в настройках принтера или роутера.": "Enter the printer IP address on your network. Find it in the printer or router settings.",
  "Например, 192.168.1.50": "For example, 192.168.1.50",
  "Сохранить": "Save",
  "Отмена": "Cancel",
  "Укажите адрес принтера": "Enter the printer address",
  "●  Подключён по сети": "●  Connected to network",
  "○  Нет связи с принтером": "○  Printer is offline",
  "Не удалось проверить подключение": "Could not check the connection",
  "Открыт «Захват изображений»": "Image Capture is open",
  "Распознаю текст…": "Recognizing text…",
  "Не удалось открыть файл": "Could not open the file",
  "Распознанный текст.txt": "Recognized text.txt",
  "Текст сохранён": "Text saved",
  "Не удалось сохранить текст": "Could not save text",
  "не задан": "not set"
]
private func L(_ text:String) -> String { english ? (translations[text] ?? text) : text }

final class DropArea: NSView {
 var onDrop: ((URL)->Void)?; private var highlighted = false
 override init(frame: NSRect) { super.init(frame:frame); registerForDraggedTypes([.fileURL]); setAccessibilityElement(true); setAccessibilityRole(.group); setAccessibilityLabel(L("Перетащите PDF или изображение для печати")) }
 required init?(coder:NSCoder){fatalError()}
 override func draggingEntered(_ sender:NSDraggingInfo)->NSDragOperation { let urls=sender.draggingPasteboard.readObjects(forClasses:[NSURL.self],options:[.urlReadingFileURLsOnly:true]) as? [URL] ?? []; guard urls.count == 1, let url=urls.first, ["pdf","png","jpg","jpeg","tif","tiff","heic","bmp"].contains(url.pathExtension.lowercased()) else {return []}; highlighted=true;needsDisplay=true;return .copy }
 override func draggingExited(_ sender:NSDraggingInfo?) {highlighted=false;needsDisplay=true}
 override func performDragOperation(_ sender:NSDraggingInfo)->Bool {highlighted=false;needsDisplay=true; guard let urls=sender.draggingPasteboard.readObjects(forClasses:[NSURL.self],options:[.urlReadingFileURLsOnly:true]) as? [URL], urls.count == 1, let url=urls.first, ["pdf","png","jpg","jpeg","tif","tiff","heic","bmp"].contains(url.pathExtension.lowercased()) else {return false}; onDrop?(url);return true}
 override func draw(_ dirtyRect:NSRect) { super.draw(dirtyRect)
  let rect=bounds.insetBy(dx:1,dy:1); let path=NSBezierPath(roundedRect:rect,xRadius:18,yRadius:18)
  (highlighted ? NSColor.controlAccentColor.withAlphaComponent(0.13) : NSColor.controlBackgroundColor).setFill(); path.fill()
  (highlighted ? NSColor.controlAccentColor : NSColor.separatorColor.withAlphaComponent(0.6)).setStroke();path.lineWidth=1;path.stroke()
  let badge=NSBezierPath(roundedRect:NSRect(x:bounds.midX-31,y:bounds.midY+37,width:62,height:62),xRadius:18,yRadius:18); NSColor.controlAccentColor.withAlphaComponent(0.13).setFill();badge.fill()

  let style=NSMutableParagraphStyle();style.alignment = .center
  let heading:[NSAttributedString.Key:Any]=[.font:NSFont.systemFont(ofSize:19,weight:.semibold),.foregroundColor:NSColor.labelColor,.paragraphStyle:style]
  let sub:[NSAttributedString.Key:Any]=[.font:NSFont.systemFont(ofSize:13),.foregroundColor:NSColor.secondaryLabelColor,.paragraphStyle:style]
  (L("Перетащите файл сюда") as NSString).draw(in:NSRect(x:10,y:bounds.midY-3,width:bounds.width-20,height:27),withAttributes:heading)
  (L("PDF, JPG, PNG и другие изображения") as NSString).draw(in:NSRect(x:10,y:bounds.midY-29,width:bounds.width-20,height:20),withAttributes:sub)
 }
}
class Controller: NSObject, NSApplicationDelegate, WKNavigationDelegate, ICDeviceBrowserDelegate {
 var currentPage=0; var languageButton:NSButton?; var languageSubtitle:NSTextField?; var addressButton:NSButton?; var scannerBrowser: ICDeviceBrowser?; var scannerView: IKScannerDeviceView?; var scannerStatus: NSTextField?; var selectedScanner: ICScannerDevice?; var window: NSWindow!; var web: WKWebView!; var body: NSView!; var content: NSView!; var status: NSTextField!; var output: NSTextView!; var toner: NSTextField!; var state: NSTextField!; var nav: [NSButton] = []; var printerHost: String { UserDefaults.standard.string(forKey:"printerHost") ?? "" }; var base: String { "http://" + printerHost }
 let blue = NSColor(calibratedRed:0.19,green:0.35,blue:0.88,alpha:1)
 func label(_ text: String, _ size: CGFloat, _ weight: NSFont.Weight = .regular, _ color: NSColor = .labelColor) -> NSTextField { let x = NSTextField(labelWithString: text); x.font = .systemFont(ofSize:size,weight:weight); x.textColor = color; x.lineBreakMode = .byTruncatingTail; return x }
 func applicationDidFinishLaunching(_ n: Notification) {
  window = NSWindow(contentRect:NSRect(x:0,y:0,width:1030,height:690),styleMask:[.titled,.closable,.miniaturizable,.resizable,.fullSizeContentView],backing:.buffered,defer:false); window.title="Pantum for Mac"; window.titlebarAppearsTransparent = true; window.minSize=NSSize(width:850,height:600); window.center()
  let root = NSView(frame:window.contentView!.bounds); root.autoresizingMask=[.width,.height]; root.wantsLayer=true; root.layer?.backgroundColor=NSColor.windowBackgroundColor.cgColor; window.contentView=root
  let sidebar = NSVisualEffectView(frame:NSRect(x:0,y:0,width:210,height:root.bounds.height)); sidebar.material = .sidebar; sidebar.blendingMode = .behindWindow; sidebar.state = .active; sidebar.autoresizingMask=[.height]; root.addSubview(sidebar)
  let brand = label("Pantum for Mac",16,.semibold); brand.frame=NSRect(x:23,y:sidebar.bounds.height-78,width:165,height:25); brand.autoresizingMask=[.minYMargin]; sidebar.addSubview(brand)
  let sub = label(L("Управление принтером"),11,.regular,.secondaryLabelColor); sub.frame=NSRect(x:24,y:sidebar.bounds.height-97,width:160,height:18); sub.autoresizingMask=[.minYMargin]; sidebar.addSubview(sub); languageSubtitle=sub
  let names=[(L("Обзор"),"square.grid.2x2"),(L("Печать"),"printer"),(L("Сканирование"),"scanner"),(L("Распознавание"),"text.viewfinder"),(L("Панель принтера"),"gearshape.2")]
  for (i,pair) in names.enumerated() { let b=NSButton(title:"  "+pair.0,target:self,action:#selector(selectNav(_:))); b.tag=i; b.bezelStyle = .inline; b.isBordered=false; b.wantsLayer=true; b.layer?.cornerRadius=9; b.contentTintColor = .secondaryLabelColor; b.alignment = .left; b.font = .systemFont(ofSize:14,weight:.medium); b.image=NSImage(systemSymbolName:pair.1,accessibilityDescription:nil); b.imagePosition = .imageLeading; b.frame=NSRect(x:16,y:sidebar.bounds.height-153-CGFloat(i)*46,width:180,height:38); b.autoresizingMask=[.minYMargin]; sidebar.addSubview(b); nav.append(b) }
  let address=NSButton(title:L("Адрес принтера…"),target:self,action:#selector(configureHost)); address.bezelStyle = .inline; address.frame=NSRect(x:16,y:25,width:178,height:28); sidebar.addSubview(address); addressButton=address; let language=NSButton(title:english ? "Русский" : "English",target:self,action:#selector(toggleLanguage));language.bezelStyle = .inline; language.frame=NSRect(x:16,y:58,width:178,height:28);sidebar.addSubview(language);languageButton=language
  content=NSView(frame:NSRect(x:210,y:0,width:root.bounds.width-210,height:root.bounds.height)); content.autoresizingMask=[.width,.height]; root.addSubview(content)
  showHome(); window.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps:true); if printerHost.isEmpty { DispatchQueue.main.async { self.configureHost() } }
 }
 func setSelected(_ index:Int) { currentPage=index; for (i,b) in nav.enumerated() { b.layer?.backgroundColor = i == index ? NSColor.controlAccentColor.withAlphaComponent(0.18).cgColor : NSColor.clear.cgColor; b.contentTintColor = i == index ? .controlAccentColor : .secondaryLabelColor } }
 func clear() { scannerBrowser?.stop(); scannerBrowser=nil; scannerView=nil; scannerStatus=nil; selectedScanner=nil; content.subviews.forEach{$0.removeFromSuperview()}; web=nil; output=nil; body=NSView(frame:content.bounds); body.autoresizingMask=[.width,.height]; content.addSubview(body) }
 func header(_ title:String,_ subtitle:String) { let t=label(title,28,.bold); t.frame=NSRect(x:40,y:body.bounds.height-86,width:body.bounds.width-80,height:38); t.autoresizingMask=[.width,.minYMargin]; body.addSubview(t); let s=label(subtitle,13,.regular,.secondaryLabelColor); s.frame=NSRect(x:42,y:body.bounds.height-113,width:body.bounds.width-84,height:20); s.autoresizingMask=[.width,.minYMargin]; body.addSubview(s) }
 func button(_ title:String,_ selector:Selector,_ x:CGFloat,_ y:CGFloat,_ width:CGFloat=180) { let b=NSButton(title:title,target:self,action:selector); b.bezelStyle = .rounded; b.controlSize = .large; b.frame=NSRect(x:x,y:y,width:width,height:38); b.autoresizingMask=[.minYMargin]; body.addSubview(b) }
 func note(_ text:String,_ y:CGFloat) -> NSTextField { let v=label(text,13,.regular,.secondaryLabelColor); v.frame=NSRect(x:42,y:y,width:body.bounds.width-84,height:24); v.autoresizingMask=[.width,.minYMargin]; body.addSubview(v); return v }
 func showHome() { setSelected(0); clear(); header(L("Мой принтер"), L("Состояние и быстрые действия"))
  let panel=NSBox(frame:NSRect(x:40,y:body.bounds.height-312,width:body.bounds.width-80,height:165)); panel.boxType = .custom; panel.cornerRadius=16; panel.fillColor = NSColor.controlBackgroundColor; panel.borderColor = NSColor.separatorColor.withAlphaComponent(0.35); panel.borderWidth=1; panel.autoresizingMask=[.width,.minYMargin]; body.addSubview(panel)
  let icon=NSImageView(frame:NSRect(x:22,y:48,width:82,height:82)); icon.image=NSImage(contentsOf: Bundle.main.url(forResource:"PrinterArtwork",withExtension:"png")!); icon.imageScaling = .scaleProportionallyUpOrDown; panel.addSubview(icon)
  let name=label("Pantum M6500W series",20,.bold); name.frame=NSRect(x:120,y:105,width:450,height:28); panel.addSubview(name)
  state=label(L("Проверяем подключение…"),13,.medium,.secondaryLabelColor); state.frame=NSRect(x:120,y:78,width:430,height:22); panel.addSubview(state)
  toner=label(L("Тонер: —"),13,.medium,.secondaryLabelColor); toner.frame=NSRect(x:120,y:46,width:430,height:22); panel.addSubview(toner)
  let section=label(L("Что вы хотите сделать?"),16,.semibold); section.frame=NSRect(x:42,y:body.bounds.height-365,width:400,height:25); section.autoresizingMask=[.minYMargin]; body.addSubview(section)
  actionCard(L("Печать"), L("PDF и изображения"), "printer", #selector(printFile), 40, body.bounds.height-495); actionCard(L("Сканирование"), L("Открыть сканер"), "scanner", #selector(scan), 240, body.bounds.height-495); actionCard(L("Настройки"), L("Панель устройства"), "gearshape", #selector(openPanel), 440, body.bounds.height-495)
  _=note((english ? "Printer address: " : "Адрес принтера: ") + (printerHost.isEmpty ? L("не задан") : printerHost),body.bounds.height-535); refresh()
 }
 func actionCard(_ title:String,_ detail:String,_ symbol:String,_ selector:Selector,_ x:CGFloat,_ y:CGFloat) { let card=NSBox(frame:NSRect(x:x,y:y,width:188,height:106)); card.boxType = .custom; card.cornerRadius=13; card.fillColor = .controlBackgroundColor; card.borderColor = NSColor.separatorColor.withAlphaComponent(0.35); card.borderWidth=1; card.autoresizingMask=[.minYMargin]; body.addSubview(card); let glyph=NSImageView(frame:NSRect(x:15,y:60,width:24,height:24)); glyph.image=NSImage(systemSymbolName:symbol,accessibilityDescription:nil); glyph.contentTintColor = .controlAccentColor; card.addSubview(glyph); let name=label(title,14,.semibold); name.frame=NSRect(x:15,y:32,width:160,height:20); card.addSubview(name); let sub=label(detail,11,.regular,.secondaryLabelColor); sub.frame=NSRect(x:15,y:13,width:160,height:17); card.addSubview(sub); let b=NSButton(title:"",target:self,action:selector); b.isBordered=false; b.frame=card.bounds; b.setAccessibilityLabel(title); card.addSubview(b) }
 @objc func toggleLanguage() { english.toggle(); UserDefaults.standard.set(english,forKey:"languageEnglish");languageButton?.title=english ? "Русский" : "English"; languageSubtitle?.stringValue=L("Управление принтером");addressButton?.title=L("Адрес принтера…"); let titles=["Обзор","Печать","Сканирование","Распознавание","Панель принтера"];for (i,b) in nav.enumerated(){ b.title="  "+L(titles[i]) }; let selected=currentPage; switch selected {case 0:showHome();case 1:showPrint();case 2:showScan();case 3:showOCR();default:showWeb()} }
 @objc func selectNav(_ sender:NSButton) { switch sender.tag { case 0: showHome(); case 1: showPrint(); case 2: showScan(); case 3: showOCR(); default: showWeb() } }
 func featurePanel(_ symbol:String,_ title:String,_ description:String,_ action:String,_ selector:Selector) { let panel=NSBox(frame:NSRect(x:40,y:body.bounds.height-390,width:body.bounds.width-80,height:235)); panel.boxType = .custom; panel.cornerRadius=16; panel.fillColor = .controlBackgroundColor; panel.borderColor = NSColor.separatorColor.withAlphaComponent(0.35); panel.borderWidth=1; panel.autoresizingMask=[.width,.minYMargin]; body.addSubview(panel); let icon=NSImageView(frame:NSRect(x:24,y:160,width:36,height:36)); icon.image=NSImage(systemSymbolName:symbol,accessibilityDescription:nil); icon.contentTintColor = .controlAccentColor; panel.addSubview(icon); let name=label(title,20,.semibold); name.frame=NSRect(x:24,y:120,width:panel.bounds.width-48,height:28); name.autoresizingMask=[.width]; panel.addSubview(name); let desc=label(description,13,.regular,.secondaryLabelColor); desc.frame=NSRect(x:24,y:90,width:panel.bounds.width-48,height:22); desc.autoresizingMask=[.width]; panel.addSubview(desc); let b=NSButton(title:action,target:self,action:selector); b.bezelStyle = .rounded; b.controlSize = .large; b.frame=NSRect(x:20,y:25,width:220,height:40); panel.addSubview(b) }
 func showPrint() { setSelected(1); clear(); header(L("Печать"), L("Подготовьте файл для печати на Pantum"))
  let drop=DropArea(frame:NSRect(x:40,y:body.bounds.height-470,width:body.bounds.width-80,height:320));drop.autoresizingMask=[.width,.minYMargin];drop.onDrop={ [weak self] url in self?.printURL(url) };body.addSubview(drop)
  let documentIcon=NSImageView(frame:NSRect(x:drop.bounds.midX-17,y:drop.bounds.midY+52,width:34,height:34));documentIcon.image=NSImage(systemSymbolName:"doc.badge.plus",accessibilityDescription:nil);documentIcon.contentTintColor = .controlAccentColor;documentIcon.autoresizingMask=[.minXMargin,.maxXMargin,.minYMargin,.maxYMargin];drop.addSubview(documentIcon)
  let choose=NSButton(title:L("Выбрать файл…"),target:self,action:#selector(printFile)); choose.bezelStyle = .rounded;choose.controlSize = .large;choose.hasDestructiveAction=false;choose.keyEquivalent="o"; choose.keyEquivalentModifierMask = [.command];choose.frame=NSRect(x:(drop.bounds.width-170)/2,y:drop.bounds.midY-89,width:170,height:34);choose.autoresizingMask=[.minXMargin,.maxXMargin,.minYMargin,.maxYMargin];drop.addSubview(choose)
  let bar=NSBox(frame:NSRect(x:40,y:body.bounds.height-555,width:body.bounds.width-80,height:65));bar.boxType = .custom;bar.cornerRadius=12;bar.fillColor = .controlBackgroundColor;bar.borderWidth=0;bar.autoresizingMask=[.width,.minYMargin];body.addSubview(bar)
  let symbol=NSImageView(frame:NSRect(x:16,y:20,width:24,height:24));symbol.image=NSImage(systemSymbolName:"printer.fill",accessibilityDescription:nil);symbol.contentTintColor = .secondaryLabelColor;bar.addSubview(symbol)
  let name=label("Pantum M6500W series",13,.semibold);name.frame=NSRect(x:52,y:33,width:300,height:18);bar.addSubview(name)
  let desc=label(L("Принтер выбирается в окне печати"),11,.regular,.secondaryLabelColor);desc.frame=NSRect(x:52,y:13,width:330,height:17);bar.addSubview(desc)
 }
 func showScan() { setSelected(2); clear(); header(L("Сканирование"), L("Автоматический поиск Pantum M6500W"))
  let msg=label(L("Ищем сканер в сети…"),14,.medium,.secondaryLabelColor);msg.frame=NSRect(x:42,y:body.bounds.height-158,width:body.bounds.width-265,height:24);msg.autoresizingMask=[.width,.minYMargin];body.addSubview(msg);scannerStatus=msg; let fallback=NSButton(title:L("Захват изображений"),target:self,action:#selector(openImageCapture));fallback.bezelStyle = .rounded;fallback.frame=NSRect(x:body.bounds.width-215,y:body.bounds.height-162,width:175,height:30);fallback.autoresizingMask=[.minXMargin,.minYMargin];body.addSubview(fallback)
  let view=IKScannerDeviceView(frame:NSRect(x:40,y:25,width:body.bounds.width-80,height:body.bounds.height-205));view.autoresizingMask=[.width,.height];view.hasDisplayModeSimple=true;view.hasDisplayModeAdvanced=true;view.mode = .simple;view.displaysDownloadsDirectoryControl=true;view.displaysPostProcessApplicationControl=false;body.addSubview(view);view.isHidden=true;scannerView=view
  let browser=ICDeviceBrowser();browser.delegate=self;browser.setValue(NSNumber(value: 0x0702), forKey:"browsedDeviceTypeMask");scannerBrowser=browser;browser.start()
  DispatchQueue.main.asyncAfter(deadline:.now()+20){ [weak self,weak browser] in guard let self=self, self.scannerBrowser === browser, self.selectedScanner == nil else{return};self.scannerStatus?.stringValue=L("Сканер не найден. Проверьте Wi‑Fi и включите принтер.") }
 }
 func deviceBrowser(_ browser: ICDeviceBrowser, didAdd device: ICDevice, moreComing: Bool) { guard browser === scannerBrowser, selectedScanner == nil, let scanner=device as? ICScannerDevice, (scanner.name ?? "").lowercased().contains("pantum"), (scanner.name ?? "").lowercased().contains("6500") else{return}; DispatchQueue.main.async { [weak self] in guard let self=self, self.scannerBrowser === browser, self.selectedScanner == nil else{return};self.selectedScanner=scanner;self.scannerStatus?.stringValue=L("Pantum M6500W найден. Подключаемся…");self.scannerView?.scannerDevice=scanner;self.scannerView?.isHidden=false;self.scannerStatus?.stringValue=L("Pantum найден. Ожидаем подключения сканера…") } }
 func deviceBrowser(_ browser: ICDeviceBrowser, didRemove device: ICDevice, moreGoing: Bool) { DispatchQueue.main.async { [weak self] in guard let self=self, self.scannerBrowser === browser, self.selectedScanner === device else{return};self.selectedScanner=nil;self.scannerView?.scannerDevice=nil;self.scannerView?.isHidden=true;self.scannerStatus?.stringValue=L("Сканер отключился. Ищем его снова…") } }

 func showOCR() { setSelected(3); clear(); header(L("Распознавание текста"), L("Преобразуйте скан или PDF в редактируемый текст"))
  button(L("Выбрать файл…"),#selector(ocr),40,body.bounds.height-170,180); button(L("Сохранить текст…"),#selector(saveText),230,body.bounds.height-170,180)
  let scroll=NSScrollView(frame:NSRect(x:40,y:80,width:body.bounds.width-80,height:body.bounds.height-280)); scroll.autoresizingMask=[.width,.height]; scroll.hasVerticalScroller=true; scroll.borderType = .bezelBorder; output=NSTextView(frame:scroll.bounds); output.font = .systemFont(ofSize:15); output.isEditable=true; scroll.documentView=output; body.addSubview(scroll)
  status=label(L("Выберите файл с текстом"),12,.regular,.secondaryLabelColor); status.frame=NSRect(x:42,y:45,width:body.bounds.width-84,height:20); status.autoresizingMask=[.width]; body.addSubview(status)
 }
 func showWeb() { if printerHost.isEmpty { configureHost(); if printerHost.isEmpty { return } }; setSelected(4); clear(); header(L("Панель принтера"), L("Все функции встроенного сайта Pantum · локальное соединение"))
  let conf=WKWebViewConfiguration(); if let cssURL=Bundle.main.url(forResource:"pantum-style",withExtension:"css"), let css=try? String(contentsOf:cssURL,encoding:.utf8), let json=try? JSONSerialization.data(withJSONObject:css,options:.fragmentsAllowed), let encoded=String(data:json,encoding:.utf8) { let js="var s=document.createElement('style');s.textContent="+encoded+";document.head.appendChild(s);"; conf.userContentController.addUserScript(WKUserScript(source:js,injectionTime:.atDocumentEnd,forMainFrameOnly:true)) }; web=WKWebView(frame:NSRect(x:25,y:20,width:body.bounds.width-50,height:body.bounds.height-150),configuration:conf); web.autoresizingMask=[.width,.height]; web.navigationDelegate=self; body.addSubview(web); web.load(URLRequest(url:URL(string:base)!))
 }
 @objc func openPanel(){showWeb()}
 @objc func configureHost() { let alert=NSAlert(); alert.messageText=L("Адрес принтера"); alert.informativeText=L("Введите IP-адрес принтера в вашей сети. Его можно найти в настройках принтера или роутера."); let field=NSTextField(frame:NSRect(x:0,y:0,width:260,height:26)); field.placeholderString=L("Например, 192.168.1.50"); field.stringValue=printerHost; alert.accessoryView=field; alert.addButton(withTitle:L("Сохранить")); alert.addButton(withTitle:L("Отмена")); if alert.runModal() == .alertFirstButtonReturn { let host=field.stringValue.trimmingCharacters(in:.whitespacesAndNewlines); guard !host.isEmpty, !host.contains("/"), !host.contains(" "), !host.contains(":") else { return }; UserDefaults.standard.set(host,forKey:"printerHost"); showHome() } }
 func refresh(){ if printerHost.isEmpty { state?.stringValue=L("Укажите адрес принтера"); return }; DispatchQueue.global(qos:.utility).async { let p=Process(); p.executableURL=URL(fileURLWithPath:"/usr/bin/ipptool"); p.arguments=["-tv","ipp://\(self.printerHost)/ipp/print","/usr/share/cups/ipptool/get-printer-attributes.test"]; let pipe=Pipe(); p.standardOutput=pipe; p.standardError=Pipe(); do { try p.run(); let d=pipe.fileHandleForReading.readDataToEndOfFile(); p.waitUntilExit(); let s=String(data:d,encoding:.utf8) ?? ""; let on=s.contains("successful-ok"); let line=s.components(separatedBy:"\n").first{$0.contains("marker-levels (integer)")}; let value=line?.components(separatedBy:"=").last?.trimmingCharacters(in:.whitespaces) ?? "—"; DispatchQueue.main.async { if self.state != nil { self.state.stringValue=on ? L("●  Подключён по сети") : L("○  Нет связи с принтером"); self.state.textColor=on ? .systemGreen : .systemOrange; self.toner.stringValue=(english ? "Toner: " : "Тонер: ") + value + (value == "—" ? "" : "%") } } } catch { DispatchQueue.main.async { self.state?.stringValue=L("Не удалось проверить подключение") } } } }
 func choose() -> URL? { let p=NSOpenPanel(); p.allowedContentTypes=[.pdf,.image]; return p.runModal() == .OK ? p.url : nil }
 @objc func printFile(){ guard let u=choose() else{return}; printURL(u) }
 func printURL(_ u:URL){ if let pdf=PDFDocument(url:u),let op=pdf.printOperation(for:NSPrintInfo.shared,scalingMode:.pageScaleDownToFit,autoRotate:true){op.showsPrintPanel=true;op.run()}else if let img=NSImage(contentsOf:u){let v=NSImageView(frame:NSRect(origin:.zero,size:img.size)); v.image=img; NSPrintOperation(view:v).run()} }
 @objc func openImageCapture(){ scannerView?.scannerDevice=nil;scannerBrowser?.stop();scannerBrowser=nil;selectedScanner=nil;scannerView?.isHidden=true;scannerStatus?.stringValue=L("Открыт «Захват изображений»"); if let u=NSWorkspace.shared.urlForApplication(withBundleIdentifier:"com.apple.Image_Capture"){NSWorkspace.shared.openApplication(at:u,configuration:NSWorkspace.OpenConfiguration())} }
 @objc func scan(){ showScan() }
 @objc func ocr(){ guard let u=choose() else{return}; status.stringValue=L("Распознаю текст…"); let dest=output!; let stat=status!; DispatchQueue.global(qos:.userInitiated).async { var images:[CGImage]=[]; if u.pathExtension.lowercased()=="pdf",let doc=PDFDocument(url:u){ for i in 0..<doc.pageCount { if let p=doc.page(at:i){let b=p.bounds(for:.mediaBox); let im=p.thumbnail(of:NSSize(width:b.width*2,height:b.height*2),for:.mediaBox); var rect=CGRect(origin:.zero,size:im.size); if let cg=im.cgImage(forProposedRect:&rect,context:nil,hints:nil){images.append(cg)}}}}else if let src=CGImageSourceCreateWithURL(u as CFURL,nil),let img=CGImageSourceCreateImageAtIndex(src,0,nil){images.append(img)}; var results:[String]=[]; var errors=0; for img in images {let req=VNRecognizeTextRequest(); req.recognitionLevel = .accurate; req.recognitionLanguages=["ru-RU","en-US"]; do {try VNImageRequestHandler(cgImage:img).perform([req]); results.append((req.results ?? []).compactMap{$0.topCandidates(1).first?.string}.joined(separator:"\n"))}catch{errors += 1}}; let result=results.joined(separator:"\n\n---\n\n"); let count=images.count; let failures=errors; DispatchQueue.main.async {dest.string=result; stat.stringValue=count == 0 ? L("Не удалось открыть файл") : failures > 0 ? (english ? "Errors: " : "Ошибок: ") + String(failures) : (english ? "Done: \(count) page(s)" : "Готово: \(count) стр.")} } }
 @objc func saveText(){guard let out=output,!out.string.isEmpty else{return};let p=NSSavePanel();p.allowedContentTypes=[.plainText];p.nameFieldStringValue=L("Распознанный текст.txt");if p.runModal() == .OK,let u=p.url {do{try out.string.write(to:u,atomically:true,encoding:.utf8);status.stringValue=L("Текст сохранён")}catch{status.stringValue=L("Не удалось сохранить текст")}}}
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool {true}
}
let app=NSApplication.shared;let delegate=Controller();app.delegate=delegate;app.setActivationPolicy(.regular);app.run()
