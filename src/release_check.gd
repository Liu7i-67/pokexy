extends HTTPRequest

const API = "https://api.github.com/repos/Liu7i-67/pokexy/releases/latest"
const RELEASES = "https://github.com/Liu7i-67/pokexy/releases"
var version:String=ProjectSettings.get_setting("application/config/version")
var message := ""
var link := ""
var button := ""
var checking := false

func _ready():
	timeout=15
	body_size_limit=1024*1024
	request_completed.connect(completed)

func check():
	checking=true
	message="正在连接 GitHub…"
	link=""
	button=""
	if request(API,["Accept: application/vnd.github+json","User-Agent: LingShou/"+version])!=OK:
		failed("无法连接 GitHub，请检查网络后重试")

func cancel():
	if checking:
		cancel_request()
		checking=false

func failed(reason):
	checking=false
	message=reason
	link=RELEASES+"/latest"
	button="查看发布页"

func completed(result,code,_headers,body):
	checking=false
	if result!=RESULT_SUCCESS or code!=200:
		failed("请求过于频繁，请稍后重试" if code in [403,429] else "检查失败，请检查网络后重试")
		return
	var json=JSON.new()
	if json.parse(body.get_string_from_utf8())!=OK or not json.data is Dictionary:
		failed("无法读取 GitHub 发布信息")
		return
	evaluate(json.data)

func numbers(tag:String) -> Array:
	var parts=tag.trim_prefix("v").split(".")
	if parts.size()!=3:
		return []
	var values=[]
	for part in parts:
		if not part.is_valid_int() or str(int(part))!=part or int(part)<0:
			return []
		values.append(int(part))
	return values

func evaluate(release:Dictionary):
	var tag=str(release.get("tag_name",""))
	var latest=numbers(tag)
	var current=numbers(version)
	if latest.is_empty() or current.is_empty() or release.get("draft",false) or release.get("prerelease",false):
		failed("无法识别正式版本号")
		return
	link=""
	button=""
	if latest<=current:
		message="已是最新版本" if latest==current else "暂无更新，GitHub 最新版为 "+tag
		return
	# Only the APK attached to this repository's release may be opened.
	var prefix=RELEASES+"/download/"+tag+"/"
	if release.get("assets") is Array:
		for asset in release.assets:
			if not asset is Dictionary:
				continue
			var file=str(asset.get("name",""))
			if file!="LingShou-"+tag.trim_prefix("v")+".apk" or asset.get("browser_download_url")!=prefix+file:
				continue
			link=prefix+file
			message="发现新版本 "+tag+"   ·   Android"
			button="下载更新包"
			return
	failed("发现新版本 "+tag+"，暂未找到安装包")

func open_link():
	if link!="" and OS.shell_open(link)!=OK:
		message="无法打开浏览器，请检查系统设置"
