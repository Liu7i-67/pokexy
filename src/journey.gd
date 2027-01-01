extends RefCounted
## Expedition state. A mark holds the exact individual seen during combat.
const CHAPTERS = ["枫溪古道","暮云山门","月下灵台","听泉竹海","白霜镜湖","九霄雷殿",
	"珠潮湾","赤窑灯市","春桃花坞","鸣沙古城","极光冰川","天河龙阙"]
const RECOMMENDED = [Vector2i(1,5),Vector2i(6,10),Vector2i(11,15),Vector2i(16,20),Vector2i(21,25),Vector2i(26,30),
	Vector2i(31,35),Vector2i(36,40),Vector2i(41,45),Vector2i(46,50),Vector2i(51,55),Vector2i(56,60)]
const SCENES = ["valley","gate","moon","spring","snow","summit",
	"tide","kiln","peach","dunes","aurora","astral"]
const NAMES = ["青芽兽","夜翼蝠","玄岩王","焰灵","壶泉鲤","金钟龟","衔风鹤","霜月兔","花冠灵","震霄蝠",
	"炉背猬","瓦角犀","纸鸢鳐","金剪螳","莲盏蛙","竹笙鹿","冰帆豹","扇焰雀","雷鼓蟹","漏沙蛇",
	"枫伞鼯","炊烟貘","铜钱獾","云梭燕","砚池螺","香菇熊","冰锥鼬","雪灯蛾","引雷鳗","镇山象",
	"抱珠獭","帆背鲸","灶火蜥","绯灯鸮","桃角羊","蜜金蜂","琥珀蝎","流风驹","冰簪海豹","星角龙"]
const KINDS = ["bud","dusk","warden","ember","koi","bell","crane","frost","bloom","volt",
	"emberhog","tilehorn","kite","mantis","lotus","reed","sail","fanbird","thunderclaw","sand",
	"maple","tapir","badger","swift","snail","capbear","stoat","moth","eel","mammoth",
	"otter","whale","gecko","owl","ram","bee","scorpion","horse","sealion","dragon"]
const RANGED_BASIC = [1,4,6,8,9,
	12,14,15,17,19,20,23,24,27,28,
	31,32,33,35,38,39]
const ELEMENT = ["木","雷","土","火","水","金","风","冰","木","雷",
	"火","土","风","金","水","木","冰","火","雷","土",
	"木","火","金","风","水","木","冰","冰","雷","土",
	"水","水","火","火","木","金","金","风","冰","雷"]
const FLYING = [1,6,9,12,17,20,23,27,
	31,33,35,39]
const COLORS = {"木":"88e186","雷":"d4abff","土":"ffc480","火":"ff8463","水":"56d2ff","金":"ffe66c","风":"71efd3","冰":"a3deff"}
const STRONG = {"金":"木","木":"土","土":"水雷","水":"火","火":"金冰","雷":"水风","风":"木","冰":"风"}
const STORY = [
	"把红果埋进土里，来年长出一圈药草。",
	"暴雨前，它会用双翼收集云里的电光。",
	"石拳合拢时，山洞里的幼兽就能安睡。",
	"灯尾狸把火星藏进尾纹，夜里为旅人点灯。",
	"旱季翻过石桥，背上的小壶沿途洒下清泉。",
	"背甲与古钟共鸣，给迷路的船只报时。",
	"衔起竹叶试风，扇动双翼把雾送出山谷。",
	"它用月牙冰杵捣碎湖冰，让小鱼透气。",
	"头顶的花盘随日转动，花粉落处草木复苏。",
	"以额冠接引雷霆，替山巅的古殿挡下天火。",
	"背刺焙熟板栗，一抖身就爆得满地都是。",
	"雨后用层叠的鼻角，把滑落的瓦片顶回屋檐。",
	"尾带绷直时，渔人就知道该顺着哪股风回家。",
	"月亮升起后，双镰咔嚓一声剪去树上枯枝。",
	"清晨用莲盏接露，鼓起喉囊喂给赶路的小兽。",
	"风穿过空心竹角，走散的小鹿循着笙声归来。",
	"它在冰面张开背帆，幼崽就躲在背风处打盹。",
	"雨停后它抖开热烘烘的尾屏，借给麻雀烘翅膀。",
	"雷雨将至，它举起鼓钳敲响山门，催人避雨。",
	"颈囊里的沙缓缓漏下，为过湖的小兽垫脚。",
	"雨点敲响枫叶，它张开飞膜罩住鸟巢。",
	"长鼻吸回余烬，山村的灶火整夜不熄。",
	"金爪刨出旧钱，刚好补上瓦片的洞。",
	"剪尾穿过云层，把雾织成一道长帘。",
	"背壳接满雨水，爬过石碑就拓下一行字。",
	"拍拍伞盖，身后的小路长满了蘑菇。",
	"用尾锥凿开冰眼，趴在洞口等虾上钩。",
	"腹灯一明一暗，领幼兽绕开冰缝。",
	"背鳍蓄满闪电，一节节点亮山阶。",
	"长鼻搬来石柱，给雨季的山溪筑堤。",
	"每逢涨潮，它把最圆的珍珠抱在胸前挡浪。",
	"背帆升起时，迷航的渔舟都跟着它回港。",
	"小蜥蜴甩掉尾尖的火星，恰好点燃一炉新瓷。",
	"腹灯忽明忽暗，它正给夜市收摊的摊主照路。",
	"桃核卡进弯角，跑过的山坡来年便开满花。",
	"六角蜜房挂在前足，送到巢里仍是温的。",
	"它将砂粒封进尾钩，等上一季就成了琥珀。",
	"鬃毛掠过沙丘时，脚下竟不留一道蹄印。",
	"它拿头顶的冰簪划开冰壳，给小海豹换气。",
	"它用双角梳理星河，把散落的雷光串成星座。"]
const BASE = [[7,8,5,4,6],[4,7,9,8,3],[10,4,2,8,10],[6,6,7,7,5],[6,9,6,6,5],[9,5,3,6,9],[5,7,10,7,4],[5,8,9,7,4],[9,10,6,7,8],[7,9,10,10,5],
	[6,5,6,8,5],[9,4,4,7,9],[4,8,10,7,4],[5,5,9,9,4],[7,9,5,5,6],[7,8,8,6,5],[8,6,6,7,7],[5,9,9,8,4],[8,5,4,9,8],[7,8,7,6,8],
	[5,8,9,6,4],[8,5,4,8,6],[7,5,6,8,7],[4,7,10,8,4],[8,10,2,6,8],
	[9,6,4,7,7],[6,5,10,9,4],[5,10,8,7,5],[6,9,8,9,4],[10,5,3,8,9],
	[8,8,6,6,7],[10,9,4,8,7],[6,6,9,9,4],[6,10,8,9,5],[9,8,5,6,9],
	[4,7,10,8,5],[8,5,7,10,7],[7,7,10,9,5],[9,9,6,7,8],[9,10,9,10,6]]
const STAT = ["生命","法力","速度","攻击","防御"]
const RATE = [0.64,0.55,0.16,0.39,0.48,0.38,0.32,0.27,0.22,0.12,
	0.57,0.44,0.42,0.37,0.4,0.32,0.31,0.29,0.24,0.28,
	0.56,0.51,0.45,0.41,0.39,0.36,0.29,0.28,0.24,0.21,
	0.41,0.24,0.39,0.26,0.29,0.38,0.31,0.24,0.24,0.16]
const TOKENS = ["凡","黄","玄","地","天"]
const MULT = [1.0,1.5,2.0,5.0,100.0]
const TALENT = [["新芽","春神"],["夜行","雷嗅"],["岩壁","山魂"],["余烬","心火"],["泉涌","沧浪"],["铜甲","金身"],["轻羽","追云"],["踏雪","月华"],["花雨","长生"],["鸣雷","雷狱"],
	["炭火","炉心"],["瓦盾","地脉"],["乘风","天游"],["快剪","流金"],["蓄露","莲心"],["轻蹄","长歌"],["厚脂","寒壁"],["暖羽","丹霞"],["甲壳","雷震"],["沙甲","流沙"],
	["叶伞","秋收"],["余温","吞炭"],["寻宝","破财"],["穿云","燕返"],["墨池","泼墨"],
	["菌衣","共生"],["凿冰","探穴"],["夜灯","凝光"],["蓄电","过载"],["厚土","筑堤"],
	["护珠","拾贝"],["扬帆","深潜"],["灶心","蜕尾"],["灯信","长明"],["桃香","花期"],
	["采蜜","蜂拥"],["琥甲","封砂"],["追沙","逐日"],["浮冰","冰心"],["星芒","天枢"]]
const TALENT_EFFECT = {
	"护珠":"满蓝时受伤减半", "拾贝":"普攻第二击回复12法力",
	"扬帆":"战技命中增加4战意", "深潜":"完美闪避获得2秒护盾",
	"灶心":"地面普攻增伤25%", "蜕尾":"受击刷新闪避并回复8法力",
	"灯信":"召唤伙伴回复25法力", "长明":"战意爆发延长2秒",
	"桃香":"第三击回复3%生命", "花期":"每波开场召唤冷却清零",
	"采蜜":"击杀缩短召唤冷却3秒", "蜂拥":"召唤伙伴加速普攻4秒",
	"琥甲":"战意过半时减伤30%", "封砂":"第三击定身小怪1.2秒",
	"追沙":"闪避缩短战技冷却1秒", "逐日":"完美闪避加速普攻5秒",
	"浮冰":"受击缩短召唤冷却2秒", "冰心":"扣蓝后过半，战技直击增伤35%",
	"星芒":"战意爆发期间增伤30%", "天枢":"满蓝施法刷新召唤",

	"新芽":"击杀回复6%生命", "春神":"每波开场回复15%生命",
	"夜行":"吸取实际伤害的8%为生命", "雷嗅":"雷击向另一敌人传导40%伤害",
	"岩壁":"受到的伤害降低18%", "山魂":"法力抵伤，最多抵消一半",
	"余烬":"火系伤害提高18%", "心火":"战技全转火，火伤提高25%",
	"泉涌":"命中额外回复4法力", "沧浪":"战技全转水，耗蓝减半",
	"铜甲":"受击向最近敌人反震金伤", "金身":"每波开场额外无敌3秒",
	"轻羽":"空中普攻增伤35%", "追云":"可三段跳，闪避冷却减半",
	"踏雪":"闪避时敌群减速1秒", "月华":"对减速或定身目标增伤50%",
	"花雨":"施放战技回复5%生命", "长生":"每场首次致命伤后回生35%",
	"鸣雷":"克制命中额外获得10战意", "雷狱":"战技全转雷，连锁威力翻倍",
	"炭火":"第三击溅射周围敌人40%伤害", "炉心":"受击获得30战意并刷新战技",
	"瓦盾":"满血时受伤减半", "地脉":"第三击命中获得0.6秒护盾",
	"乘风":"风刃折返保留全部威力", "天游":"战技全转风，三刃齐发并折返",
	"快剪":"第三击无视防御", "流金":"生命低于四成的目标受双倍伤害",
	"蓄露":"战技少消耗8法力", "莲心":"满蓝施法回血12%并护身2秒",
	"轻蹄":"命中缩短闪避冷却0.2秒", "长歌":"命中缩短召唤冷却0.6秒",
	"厚脂":"火与冰系来伤减半", "寒壁":"受击冻结周围小怪1.5秒",
	"暖羽":"完美闪避回复10%生命", "丹霞":"击杀引爆火羽，波及附近敌人",
	"甲壳":"对霸体敌人增伤45%", "雷震":"完美闪避刷新召唤并蓄满战意",
	"沙甲":"受击令敌群减速2秒", "流沙":"命中缩短战技冷却0.4秒",
	"叶伞":"空中受伤减少30%", "秋收":"击杀回复30法力",
	"余温":"受击回复15法力", "吞炭":"火系来伤减半并增加20战意",
	"寻宝":"普攻首击增加6战意", "破财":"满血目标受到的伤害提高60%",
	"穿云":"对飞行或浮空目标增伤35%", "燕返":"完美闪避后立即可再闪避",
	"墨池":"每波开场回复35法力", "泼墨":"受击令周围小怪定身1秒",
	"菌衣":"生命不足一半时减伤25%", "共生":"召唤伙伴回复12%生命",
	"凿冰":"冰系伤害提高20%", "探穴":"第三击命中刷新闪避",
	"夜灯":"每波开场增加20战意", "凝光":"满蓝施法增加35战意",
	"蓄电":"克制命中额外回复10法力", "过载":"法力不足三成时增伤45%",
	"厚土":"受击后无敌延长0.5秒", "筑堤":"召唤伙伴获得3秒护盾"
}
const CONVERT = {"心火":"火","沧浪":"水","雷狱":"雷","天游":"风"}
const NICK_LIMIT=6
const WAVES = [
	[[0,1,0],[21,4,10,20],[2]],
	[[5,12,3],[22,23,11,3],[6,0]],
	[[1,7,13],[24,17,6,0],[8,4]],
	[[4,15,6,14],[8,5,25,6],[5,4,4]],
	[[7,4,26,16],[19,27,6,4],[7,1,5]],
	[[9,18,28,3],[8,6,29,5],[9,3,6]],
	[[30,4,14],[30,24,12],[31]],
	[[32,10,21],[33,32,17,3],[33,32,21]],
	[[35,0,8],[34,35,15,25],[34,35,0]],
	[[36,19,22],[37,36,11,23],[37,36,19]],
	[[38,7,16],[38,27,26,4],[38,16,27]],
	[[39,28,18],[37,33,31,9],[39,35,30]]]
const HINT = ["跳过震地，木系可破土甲","冰与雷能击落风鹤","金系破花冠，躲开落雷","用火克金，避开水弹","火克冰，闪避冰柱","用土系迎战雷殿之主",
	"潮涌三连，朝浪头闪避","火阵围拢，留在两侧之间","花雨交错，移到空隙",
	"沙暴追身，别原地停留","冰刺夹击后回到原位","星雷先近后远，折返躲避"]
const SLOTS = ["武器","防具","饰品","法宝"]
const SETS = ["枫火","云霞","月影","碧波","霜华","天雷"]
const SUFFIX = ["刃","甲","佩"]
const RELICS = ["枫火葫芦","云霞履","月影镜","碧波珠","霜华扇","天雷鼓"]
const TRAITS = ["每 6 秒回复 8% 生命","闪避冷却缩短 30%","每波开始获得 2 秒护盾","战技基础消耗降至 15 法力","战技命中减速敌群","战意积累提高 50%"]
const GEAR_STAT = [3,4,0,1]
# Indexed like STAT. Relic growth is stored in tenths to survive save round trips.
const ASPECT = ["火","水","木","金","土"]
const AFFIX_LOW = [5,4,6,1,1]
const AFFIX_HIGH = [12,10,15,3,3]
const ASPECT_SCALE = [.55,.45,.65,.12,.12]
# name, element, base damage, effect. Keep saved move IDs stable. 10..11 level, 12..19 stone, others signature.
const MOVES = [
	["萌芽","木",38,"heal"],["电弧","雷",51,"chain"],["山镇","土",42,"guard"],
	["炎弹","火",51,"bolt"],["涌泉","水",44,"heal"],["金鸣","金",44,"guard"],
	["风羽","风",37,"fan"],["冰棱","冰",46,"slow"],["万花","木",57,"heal"],["霆怒","雷",69,"chain"],
	["逐风","风",41,"fan"],["镇岳","土",56,"guard"],
	["青藤","木",39,"heal"],["惊雷","雷",51,"chain"],["碎岩","土",58,"bolt"],["流火","火",42,"fan"],
	["水镜","水",43,"guard"],["金针","金",62,"bolt"],["风刃","风",46,"fan"],["寒潮","冰",53,"slow"],
	["爆栗","火",55,"bolt"],["镇瓦","土",43,"guard"],["分岚","风",36,"fan"],
	["断枝","金",61,"bolt"],["甘露","水",42,"heal"],["春曲","木",47,"heal"],
	["凝霜","冰",50,"slow"],["流霞","火",40,"fan"],["震鼓","雷",58,"chain"],["沙垒","土",48,"guard"],
	["枫雨","木",38,"fan"],["喷炭","火",54,"bolt"],["钱盾","金",46,"guard"],["织岚","风",39,"fan"],
	["墨涌","水",45,"heal"],["菌生","木",48,"heal"],["尾锥","冰",57,"bolt"],["霜灯","冰",49,"slow"],
	["引电","雷",60,"chain"],["岩堤","土",51,"guard"],
	["珠幕","水",48,"guard"],["卷潮","水",39,"fan"],["流焰","火",59,"bolt"],
	["灯雨","火",40,"fan"],["桃露","木",50,"heal"],["采金","金",38,"fan"],
	["钩月","金",65,"bolt"],["风驰","风",43,"fan"],["冰汐","冰",53,"slow"],
	["星落","雷",69,"chain"]]
const EFFECT = {"heal":"回复生命","chain":"连锁伤害","guard":"短暂无敌","bolt":"穿透重击","fan":"三向齐射","slow":"减速敌群"}
const IMPACT = {"火":"首击爆燃","雷":"引雷连锁","风":"中刃折返","土":"岩柱挑空","冰":"冰封小怪","金":"飞剑追击","木":"藤蔓定身","水":"命中回蓝"}
const STONE = [12,13,14,15,16,17,18,19,12,13,
	15,14,18,17,16,12,19,15,13,14,
	12,15,17,18,16,12,19,19,13,14,
	16,16,15,15,12,17,17,18,19,13]
const MAX_LEVEL = 99
const MAX_LUCK = 20
const MOVE_CAP = 5
const MOVE_COST = 50
const CONVERSION_COST = 20
const MOVE_POWER_STEP = .20
const MOVE_MANA_STEP = 3
const TOKEN_COST = [20,50,100,200]
const DROP_CHANCE = [.20,.45]
# Weights after the drop check. The first island substitutes a pill for thunder crystals.
const FIELD_WEIGHTS = {"ore":33,"token":25,"stone":18,"mark":12,"gear":9,"fusion":3}
const BOSS_WEIGHTS = {"gear":20,"stone":18,"pill":14,"ore":19,"mark":10,"essence":10,"fusion":5,"token":4}
const TOKEN_WEIGHTS = [650,240,80,25,5]
const DRAW_COST = 50
# The menu and the roll share weights out of 100.
const PRIZES = [
	{"type":"coin","name":"灵币 ×20","icon":"coin","weight":15},
	{"type":"fusion","name":"融灵石","icon":"fusion","weight":10},
	{"type":"ore","name":"灵铁","icon":"supply","weight":10},
	{"type":"pill","name":"经验丹","icon":"pill","weight":17},
	{"type":"stone","name":"随机技能石","icon":"stone0","weight":14},
	{"type":"gear","name":"凡阶装备","icon":"gear0","weight":14},
	{"type":"token","name":"玄令","icon":"token2","weight":10,"rank":2},
	{"type":"token","name":"地令","icon":"token3","weight":8,"rank":3},
	{"type":"token","name":"天令","icon":"token4","weight":2,"rank":4}]
const PILL_XP = 90
const STAR_NAMES = ["长生","灵泉","掠影","破军","玄甲"]
const STAR_STEP = [24,10,8,4,3]
const STAR_CAP = 12
const RARE = ["不灭","澄明","追风","弑星","磐石"]
const VOID_NAMES = ["裂空刃","夜幕甲","星涡佩"]
var stardust := 0
var star_ranks := [0,0,0,0,0]
var void_best := 0
const PERK_CAP=3
const ORE_COST=[0,4,10,20,36]
const GRADE_POWER=[100,140,195,270,370]
const PERKS=[
	["汲血","命中吸取实际伤害的 4% 生命"],
	["灵潮","命中额外恢复 3 法力"],
	["追雷","命中有 20% 概率引雷攻击另一目标"],
	["裂冰","命中有 15% 概率使敌群减速 1 秒"],
	["收割","对生命不足三成的敌人增伤 25%"],
	["流光","命中有 25% 概率使战技冷却减少 1 秒"],
	["星爆","击杀时爆炸，波及附近敌人"],
	["焰心","战意爆发期间额外增伤 35%"],
	["天罚","命中有 20% 概率造成双倍伤害"],
	["涅槃","击杀恢复 6% 生命和 10 战意"]]
var plans=[0,0,0,0,0]
var ore=0
var fusion_stones=0
var play_seconds := 0.0
const SAVE_KEYS = ["play_seconds","fusion_stones","plans","ore","stardust","star_ranks","void_best","pills","team","marks","tokens","stones","gear","catalog","seen","leader","assist","coins","stage","unlocked","cleared","essence","wins"]
var rng = RandomNumberGenerator.new()
var coins := 0
var pills := 0
var stage := 0
var unlocked := 0
var cleared := false
var team := []
var marks := []
var tokens := [5,2,1,0,0]
var stones := [0,0,0,0,0,0,0,0]
var gear := []
var catalog := []
var seen := []
var leader := 0
var assist := -1
var essence := 0
var wins := 0
var haul := {}
var level:int:
	get: return team[leader].lv
var partner:int:
	get: return team[assist].kind if assist>=0 else -1
var collected:int:
	get:
		var bits=0
		for k in seen:
			bits |= 1<<k
		return bits

func signature(k:int) -> int:
	return k if k<10 else k+10

func basic_style(k):
	return "远程普攻" if k in RANGED_BASIC else "近战普攻"

func _init():
	rng.randomize()
	adopt(individual(3))
	# A separate welcome gift keeps the first contract tutorial independent of wild rolls.
	marks.append(individual(0))
	tokens[4]=1

func individual(kind:int) -> Dictionary:
	var iv=[]
	for i in 5:
		iv.append(rng.randi_range(1,10))
	var roll=rng.randf()
	var size=1 if roll<.01 else (-1 if roll<.02 else 0)
	var options=[0,3,4] if size>0 else [1,2]
	var holy=rng.randf()<.001
	return {"kind":kind,"lv":1,"xp":0,"iv":iv,"hidden":rng.randf()<.05,"size":size,
		"scale":1.0+size*rng.randf_range(.10,.50),"boost":options[rng.randi()%options.size()] if size else -1,
		"halo":Color.from_hsv(rng.randf(),.69,1).to_html(false) if holy else "",
		"bless":rng.randi_range(0,4) if holy else -1,"move":signature(kind),"learned":[],"move_levels":{},"worn":[-1,-1,-1,-1]}

func adopt(unit):
	# Wild individuals and unclaimed marks have no luck roll until acquired.
	if not unit.has("luck"):
		unit.luck=rng.randi_range(0,MAX_LUCK)
	if not unit.has("move_levels"):
		unit.move_levels={}
	team.append(unit)
	if not seen.has(unit.kind):
		seen.append(unit.kind)
	if team.size()>1 and assist<0:
		assist=team.size()-1

# Resolve all old indices together so a double loss cannot remove a substitute.
func remove_units(indices:Array) -> bool:
	var survivors=[]
	var remap={-1:-1}
	for i in team.size():
		remap[i]=-1
		if i not in indices:
			remap[i]=survivors.size()
			survivors.append(team[i])
	if survivors.size()==team.size():
		return false
	for item in gear:
		if item.owner>=0:
			item.owner=remap.get(item.owner,-1)
	team=survivors
	leader=remap[leader]
	assist=remap[assist]
	if leader<0:
		leader=maxi(0,assist)
		assist=-1
	if team.is_empty():
		adopt(individual(3))
	return true

func stone_yield(u,contracted:bool) -> int:
	return (2 if contracted else 1)+2*int(u.size!=0)+4*int(u.bless>=0)

func convert_mark(index:int) -> int:
	if index<0 or index>=marks.size() or coins<CONVERSION_COST:
		return 0
	var gain=stone_yield(marks[index],false)
	marks.remove_at(index)
	coins-=CONVERSION_COST
	fusion_stones+=gain
	return gain

func release_value(indices:Array) -> int:
	if indices.is_empty() or indices.size()>=team.size():
		return 0
	var unique={}
	var gain=0
	for i in indices:
		if not i is int or i<0 or i>=team.size() or unique.has(i) or team[i].get("locked",false):
			return 0
		unique[i]=true
		gain+=stone_yield(team[i],true)
	return gain

func release_units(indices:Array) -> int:
	var gain=release_value(indices)
	if gain>0 and remove_units(indices):
		fusion_stones+=gain
		return gain
	return 0

func release_unit(index:int) -> bool:
	return release_units([index])>0

func display_name(u):
	var nickname=u.get("nickname","")
	return nickname if nickname!="" else NAMES[u.kind]

func rename_unit(index:int,value:String):
	if index<0 or index>=team.size():
		return
	var nickname=value.strip_edges().left(NICK_LIMIT)
	if nickname.is_empty():
		team[index].erase("nickname")
	else:
		team[index].nickname=nickname

func fusion_cost(a:int,b:int) -> Dictionary:
	if a==b or mini(a,b)<0 or maxi(a,b)>=team.size() or team[a].kind!=team[b].kind:
		return {}
	var special=int(form(team[a])!="")+int(form(team[b])!="")
	return {"coins":100+100*special,"stones":2+2*special}

func fuse(a:int,b:int) -> int:
	var price=fusion_cost(a,b)
	if price.is_empty() or coins<price.coins or fusion_stones<price.stones:
		return -1
	var u=team[a]
	var v=team[b]
	for i in 5:
		if rng.randi_range(0,1):
			u.iv[i]=v.iv[i]
	if v.lv>u.lv or (v.lv==u.lv and v.xp>u.xp):
		u.lv=v.lv
		u.xp=v.xp
	# Size is exclusive. The halo and its blessing form an independent pair.
	if v.size!=0 and (u.size==0 or rng.randi_range(0,1)):
		u.size=v.size
		u.scale=v.scale
		u.boost=v.boost
	if v.bless>=0 and (u.bless<0 or rng.randi_range(0,1)):
		u.bless=v.bless
		u.halo=v.halo
	u.hidden=u.hidden or v.hidden
	u.luck=maxi(u.luck,v.luck)
	for m in v.learned:
		if m not in u.learned:
			u.learned.append(m)
	for m in v.move_levels:
		u.move_levels[m]=maxi(move_level(u,m),v.move_levels[m])
	coins-=price.coins
	fusion_stones-=price.stones
	# The merged unit takes the higher priority slot if either was deployed.
	if leader==b:
		leader=a
		if assist==a:
			assist=-1
	elif assist==b and leader!=a:
		assist=a
	remove_units([b])
	return a-int(b<a)

func star_cost(i:int) -> int:
	return 5+star_ranks[i]*3

func upgrade_star(i:int) -> bool:
	if i<0 or i>=5 or star_ranks[i]>=STAR_CAP or stardust<star_cost(i):
		return false
	stardust-=star_cost(i)
	star_ranks[i]+=1
	return true

func export_data() -> Dictionary:
	var data={}
	for key in SAVE_KEYS:
		data[key]=get(key)
	return data.duplicate(true)

func restore(data:Dictionary) -> bool:
	var migrated=not data.has("team") or data.has("stars") or data.has("claims")
	play_seconds=0.0
	pills=0
	plans=[0,0,0,0,0]
	ore=0
	fusion_stones=0
	if data.has("team") and not data.team.is_empty():
		for key in SAVE_KEYS:
			if data.has(key):
				set(key,data[key])
		# A completed six-island save had no next stage to unlock.
		if cleared and unlocked==5:
			unlocked=6
			cleared=false
			migrated=true
	elif data.has("level"):
		coins=data.get("coins",0)
		team[leader].lv=clampi(data.level,1,MAX_LEVEL)
		stage=clampi(data.get("stage",0),0,2)
		unlocked=clampi(data.get("unlocked",0),0,2)
		for i in 3:
			if data.get("collected",0)&(1<<i):
				adopt(individual(i))
				if data.get("partner",-1)==i:
					assist=team.size()-1
		if data.get("cleared",false):
			unlocked=3

	for u in team:
		if not u.has("luck"):
			u.luck=rng.randi_range(0,MAX_LUCK)
			migrated=true
	for item in gear:
		if migrate_perks(item):
			migrated=true
		if not item.has("grade"):
			item.grade=0
			migrated=true
		if item.owner!=-2 and not item.has("affixes") and not item.has("aspects"):
			roll_extras(item)
			migrated=true
	# Both the roster and unclaimed marks from earlier saves lack XP.
	for u in team+marks:
		if not u.has("move_levels"):
			u.move_levels={}
			migrated=true
		u.lv=clampi(u.lv,1,MAX_LEVEL)
		u.xp=clampi(u.get("xp",0),0,xp_needed(u)-1) if u.lv<MAX_LEVEL else 0
	return migrated

func form(unit):
	return ("巨灵" if unit.size>0 else ("玲珑" if unit.size<0 else ""))+("圣" if unit.bless>=0 else "")

func form_info(u):
	var details=[]
	if u.size!=0:
		details.append(("巨灵" if u.size>0 else "玲珑")+" 体型%d%% · "%roundi(u.scale*100)+STAT[u.boost]+" +30%")
	if u.bless>=0:
		details.append("圣光 "+STAT[u.bless]+" +50%")
	return "    ".join(details) if details else "普通形态   ·   "+ELEMENT[u.kind]+"系"

func gift(u):
	return TALENT[u.kind][int(u.hidden)]

func talent(u):
	var key=gift(u)
	return ("隐 · " if u.hidden else "")+key+"   "+TALENT_EFFECT[key]

func move_level(u,id):
	return u.get("move_levels",{}).get(id,1)

func matching_stone(u,id):
	return id>=12 and id<20 and MOVES[id][1]==ELEMENT[u.kind]

func move_stone(id):
	# Learning, upgrades and affinity use the original element, before talent conversion.
	for m in range(12,20):
		if MOVES[m][1]==MOVES[id][1]:
			return m
	return -1

func can_upgrade_move(index,id):
	if index<0 or index>=team.size() or id<0 or id>=MOVES.size():
		return false
	var u=team[index]
	var lv=move_level(u,id)
	return id in allowed(u) and lv<MOVE_CAP and coins>=lv*MOVE_COST and stones[move_stone(id)-12]>0

func upgrade_move(index,id):
	if not can_upgrade_move(index,id):
		return false
	var u=team[index]
	var lv=move_level(u,id)
	coins-=lv*MOVE_COST
	stones[move_stone(id)-12]-=1
	u.move_levels[id]=lv+1
	return true

func effective_move(u,id,preview_level=0):
	var move=MOVES[id].duplicate()
	var lv=preview_level if preview_level>0 else move_level(u,id)
	var bonus=1.5 if matching_stone(u,id) else 1.0
	move[2]=roundi(move[2]*(1.0+MOVE_POWER_STEP*(lv-1))*bonus)
	var key=gift(u)
	if not CONVERT.has(key):
		return move
	move[1]=CONVERT[key]
	if key=="天游":
		move[3]="fan"
	elif key=="雷狱":
		move[3]="chain"
	elif move[3]=="chain" and move[1]!="雷":
		move[3]="bolt"
	return move

func stats(unit,owned=true) -> Array:
	var scores=[]
	for i in 5:
		var points=BASE[unit.kind][i]*2+unit.iv[i]
		var v=[78,52,325,5,0][i]+points*[3,2,5,.78,.39][i]+(unit.lv-1)*[13,4,4,3,1][i]
		if unit.boost==i:
			v*=1.3
		if unit.bless==i:
			v*=1.5
		for idx in unit.worn:
			if idx>=0:
				v+=item_stat(gear[idx],i)
		if owned:
			v+=STAR_STEP[i]*star_ranks[i]
		scores.append(roundi(v))
	return scores

func xp_needed(u):
	return 60+12*(u.lv-1)

func xp_text(u):
	return "已满级" if u.lv>=MAX_LEVEL else "经验 %d / %d"%[u.xp,xp_needed(u)]

# Return the actual gain, excluding any overflow beyond the level cap.
func add_xp(u,amount):
	if amount<=0 or u.lv>=MAX_LEVEL:
		return 0
	u.xp+=amount
	while u.lv<MAX_LEVEL and u.xp>=xp_needed(u):
		u.xp-=xp_needed(u)
		u.lv+=1
	if u.lv==MAX_LEVEL:
		amount-=u.xp
		u.xp=0
	return amount

func use_pill(id):
	if id<0 or id>=team.size() or pills<=0 or team[id].lv>=MAX_LEVEL:
		return 0
	pills-=1
	return add_xp(team[id],PILL_XP)

func evo_target(k):
	return {0:8,1:9}.get(k,-1)

func evolve(id):
	var u=team[id]
	var next=evo_target(u.kind)
	if next<0 or (u.kind==0 and u.lv<4) or (u.kind==1 and essence<1):
		return false
	if u.kind==1:
		essence-=1
	var previous=signature(u.kind)
	if u.move_levels.has(previous):
		u.move_levels[signature(next)]=u.move_levels[previous]
		u.move_levels.erase(previous)
	u.kind=next
	u.move=signature(next)
	if not seen.has(next):
		seen.append(next)
	return true

func compatible(k,m):
	if m<12 or m>=12+stones.size():
		return false
	return MOVES[m][1]==ELEMENT[k] or STRONG[ELEMENT[k]].contains(MOVES[m][1]) or (k+m)%3==0

func allowed(u):
	var list=[signature(u.kind)]
	if u.lv>=2:
		list.append(10)
	if u.lv>=5:
		list.append(11)
	list.append_array(u.learned)
	return list

func set_move(id,m):
	var u=team[id]
	if not allowed(u).has(m):
		if not compatible(u.kind,m) or stones[m-12]<1:
			return false
		stones[m-12]-=1
		u.learned.append(m)
	u.move=m
	return true

func factor(a,d):
	if STRONG[a].contains(d):
		return 1.5
	if STRONG[d].contains(a):
		return .75
	return 1.0

func chance(unit,rank):
	return minf(1.0,RATE[unit.kind]*MULT[rank])

func discard_mark(index):
	if index<0 or index>=marks.size():
		return false
	marks.remove_at(index)
	return true

func contract(index,rank):
	if index<0 or index>=marks.size() or rank<0 or rank>=5 or tokens[rank]<1:
		return -1
	var u=marks[index]
	tokens[rank]-=1
	marks.remove_at(index)
	if rng.randf()<chance(u,rank) or chance(u,rank)>=1.0:
		adopt(u)
		return 1
	return 0

func item_name(id):
	if id%4==3:
		return RELICS[floori(id/4.0)]
	return SETS[floori(id/4.0)]+SUFFIX[id%4]

func span(id):
	var region=floori(id/4.0)
	var low=[3,3,14,12][id%4]+region*[2,1,6,5][id%4]
	return [low,low+[3,3,10,9][id%4]]

func roll_item(id):
	var limits=span(id)
	var item={"id":id,"value":rng.randi_range(limits[0],limits[1]),"owner":-1,"grade":0,"perks":[]}
	roll_extras(item)
	if rng.randf()<.20:
		item.perks.append(rng.randi_range(0,1))
	return item

func gear_name(item):
	if item.has("void"):
		return (RARE[item.rare]+"·" if item.has("rare") else "")+VOID_NAMES[item.id%4]
	return item_name(item.id)

func grade_name(item):
	return TOKENS[item.get("grade",0)]+"阶"

func gear_cap(item,grade=-1):
	var base=span(item.id)[1]*(2 if item.has("void") else 1)
	return roundi(base*GRADE_POWER[item.get("grade",0) if grade<0 else grade]*.01)

func migrate_perks(item):
	if item.has("perks"):
		return false
	item.perks=[item.perk] if item.has("perk") else []
	item.erase("perk")
	return true

func perk_name(id):
	return TOKENS[id >> 1]+"·"+PERKS[id][0]

func perk_text(id):
	return perk_name(id)+"   "+PERKS[id][1]

func can_inscribe(idx:int,rank:int,replace:int=-1) -> bool:
	if idx<0 or idx>=gear.size() or rank<1 or rank>=plans.size() or plans[rank]<1:
		return false
	var item=gear[idx]
	if item.owner==-2 or item.get("locked",false):
		return false
	if item.perks.size()==PERK_CAP:
		return replace>=0 and replace<PERK_CAP
	return item.perks.size()<PERK_CAP and replace==-1

func inscribe(idx:int,rank:int,replace:int=-1) -> int:
	if not can_inscribe(idx,rank,replace):
		return -1
	var item=gear[idx]
	var id=rng.randi_range(0,2*rank+1)
	if replace<0:
		item.perks.append(id)
	else:
		item.perks[replace]=id
	item.inscribed=true
	plans[rank]-=1
	return id

# Use the same weights for item contributions and the final stat sheet.
const SCORE_WEIGHTS=[1,2,1,8,6]

func effect_score(item):
	var score=60 if item.id%4==3 else 0
	for id in item.perks:
		score+=20+10*(id >> 1)
	return score

func gear_score(item):
	var score=effect_score(item)
	for i in STAT.size():
		score+=item_stat(item,i)*SCORE_WEIGHTS[i]
	return score

func combat_power(u):
	var sheet=stats(u)
	var score=2*effective_move(u,u.move)[2]
	for i in STAT.size():
		score+=sheet[i]*SCORE_WEIGHTS[i]
	for idx in u.worn:
		if idx>=0:
			score+=effect_score(gear[idx])
	return score

func can_upgrade(idx,rank):
	if idx<0 or idx>=gear.size() or rank<1 or rank>=TOKENS.size():
		return false
	var item=gear[idx]
	return item.owner!=-2 and not item.get("locked",false) and rank>item.grade and ore>=ORE_COST[rank]

func upgrade_item(idx,rank):
	if not can_upgrade(idx,rank):
		return false
	var item=gear[idx]
	ore-=ORE_COST[rank]
	# Keep the original roll and all spent tempering. Inscriptions are independent of grade.
	item.value+=gear_cap(item,rank)-gear_cap(item)
	if item.id%4!=3:
		var pool=range(5)
		pool.erase(GEAR_STAT[item.id%4])
		for i in item.affixes:
			pool.erase(i)
			item.affixes[i]+=(rank-item.grade)*maxi(1,roundi(AFFIX_HIGH[i]*.25))
		while item.affixes.size()<mini(3,rank+1):
			var i=pool.pop_at(rng.randi_range(0,pool.size()-1))
			item.affixes[i]=rng.randi_range(AFFIX_LOW[i],AFFIX_HIGH[i])+rank*maxi(1,roundi(AFFIX_HIGH[i]*.25))
	item.grade=rank
	return true

func roll_plan():
	var n=rng.randi_range(1,100)
	return {"type":"plan","rank":1 if n<=55 else (2 if n<=83 else (3 if n<=96 else 4))}

func roll_void_item(depth:int):
	var id=20+rng.randi_range(0,2)
	var item=roll_item(id)
	item["void"]=true
	item.value=roundi(span(id)[1]*(1.40+minf(.40,depth*.01)))+rng.randi_range(0,2)
	var pool=range(5)
	pool.erase(GEAR_STAT[id%4])
	item.affixes.clear()
	for n in 3:
		var i=pool.pop_at(rng.randi_range(0,pool.size()-1))
		item.affixes[i]=rng.randi_range(AFFIX_HIGH[i],AFFIX_HIGH[i]*2)
	if depth%5==0 or rng.randf()<.25:
		item.rare=rng.randi_range(0,4)
	return item

func roll_extras(item):
	var pool=range(STAT.size())
	if item.id%4==3:
		item.growth=rng.randi_range(10,20)
		item.aspects=[pool.pop_at(rng.randi_range(0,4))]
		if rng.randf()<.20:
			item.aspects.append(pool[rng.randi_range(0,3)])
		return
	pool.erase(GEAR_STAT[item.id%4])
	var roll=rng.randf()
	var count=3 if roll<.05 else (2 if roll<.30 else 1)
	item.affixes={}
	for n in count:
		var i=pool.pop_at(rng.randi_range(0,pool.size()-1))
		item.affixes[i]=rng.randi_range(AFFIX_LOW[i],AFFIX_HIGH[i])

func extra_stat(item,i):
	if item.id%4==3:
		if i in item.aspects:
			return roundi(item.value*item.growth*.1*ASPECT_SCALE[i])
		return 0
	return item.affixes.get(i,0)+(STAR_STEP[i]*3 if item.get("rare",-1)==i else 0)

func item_stat(item,i):
	return (item.value if GEAR_STAT[item.id%4]==i else 0)+extra_stat(item,i)

func item_summary(item):
	var extras=[]
	for i in STAT.size():
		var amount=extra_stat(item,i)
		if amount:
			extras.append((ASPECT[i]+"·" if item.id%4==3 else "")+STAT[i]+" +"+str(amount))
	return "   ".join(extras)

func give_item(id):
	return store_item(roll_item(id))

func store_item(item):
	var id=item.id
	gear.append(item)
	if not catalog.has(id):
		catalog.append(id)
	return gear.size()-1

func equip(who,idx):
	if idx<0 or idx>=gear.size() or gear[idx].owner == -2:
		return false
	var item=gear[idx]
	var slot=item.id%4
	var prev=team[who].worn[slot]
	if item.owner>=0 and item.owner!=who:
		return false
	if prev>=0:
		gear[prev].owner=-1
	team[who].worn[slot]=-1
	if prev!=idx:
		item.owner=who
		team[who].worn[slot]=idx
	return true

func sale_price(idx:int) -> int:
	if idx<0 or idx>=gear.size() or gear[idx].owner!=-1 or gear[idx].get("locked",false):
		return 0
	var item=gear[idx]
	var base=10+5*floori(item.id/4.0)
	return base*(3 if item.id%4==3 else 1)+item.value-span(item.id)[0]

func sell(idx:int) -> int:
	var price=sale_price(idx)
	if price>0:
		# As in forging, preserve the indices in every team member's worn slots.
		gear[idx].owner=-2
		coins+=price
	return price

func temper_cost(item):
	return 30+10*floori(item.id/4.0)

func temper(who,slot):
	var idx=team[who].worn[slot]
	if idx<0:
		return false
	var item=gear[idx]
	var cost=temper_cost(item)
	if coins<cost or item.value>=gear_cap(item):
		return false
	coins-=cost
	item.value+=1
	return true

func materials(region):
	var result=[]
	for slot in 3:
		var best=-1
		for i in gear.size():
			var item=gear[i]
			if item.has("void") or item.get("inscribed",false) or item.grade>0 or item.get("locked",false) or item.id!=region*4+slot or item.owner!=-1:
				continue
			if best<0 or item.value<gear[best].value or (item.value==gear[best].value and item.affixes.size()<gear[best].affixes.size()):
				best=i
		result.append(best)
	return result

func forge(region):
	var ids=materials(region)
	if ids.has(-1):
		return -1
	for i in ids:
		gear[i].owner=-2
	return give_item(region*4+3)

func can_combine(rank):
	return rank>=0 and rank<TOKEN_COST.size() and tokens[rank]>=3 and coins>=TOKEN_COST[rank]

func combine_tokens(rank):
	if not can_combine(rank):
		return false
	tokens[rank]-=3
	coins-=TOKEN_COST[rank]
	tokens[rank+1]+=1
	return true

func record(tag,count=1):
	haul[tag]=haul.get(tag,0)+count

func drop_multiplier() -> float:
	var luck=float(team[leader].luck)
	if assist>=0 and assist!=leader:
		luck=(luck+team[assist].luck)*0.5
	return 1.0+luck/MAX_LUCK

func drop_rate(base:float) -> float:
	return minf(1.0,base*drop_multiplier())

# Special forms reserve the only slot for their mark. Luck changes the first roll only.
func drops(u,boss):
	if form(u)!="":
		return [{"type":"mark","unit":u.duplicate(true)}]
	if rng.randf()>=drop_rate(DROP_CHANCE[int(boss)]):
		return []
	var weights=BOSS_WEIGHTS if boss else FIELD_WEIGHTS
	var roll=rng.randi_range(1,100)
	for key in weights:
		roll-=weights[key]
		if roll>0:
			continue
		match key:
			"mark": return [{"type":"mark","unit":u.duplicate(true)}]
			"gear": return [{"type":"gear","item":roll_item(gear_region(stage)*4+rng.randi_range(0,2))}]
			"stone": return [{"type":"stone","move":STONE[u.kind]}]
			"ore": return [{"type":"ore","count":1}]
			"essence": return [{"type":"essence" if stage>=1 else "pill"}]
			"token":
				var tier=rng.randi_range(1,1000)
				for i in TOKEN_WEIGHTS.size():
					tier-=TOKEN_WEIGHTS[i]
					if tier<=0:
						return [{"type":"token","rank":i}]
			_: return [{"type":key}]
	return []

func loot_name(drop):
	match drop.type:
		"fusion": return "融灵石"
		"coin": return "灵币 ×%d"%drop.count
		"pill": return "经验丹"
		"plan": return TOKENS[drop.rank]+"阶图纸"
		"ore": return "灵铁"
		"mark": return form(drop.unit)+NAMES[drop.unit.kind]+"印记"
		"token": return TOKENS[drop.rank]+"令"
		"stone": return MOVES[drop.move][0]+"石"
		"gear": return item_name(drop.item.id)
		"essence": return "雷晶"
		_: return "灵币"

func collect(drop,track_haul=true):
	match drop.type:
		"coin":
			coins+=drop.count
			return
		"fusion": fusion_stones+=1
		"plan": plans[drop.rank]+=1
		"ore": ore+=drop.count
		"pill": pills+=1
		"mark": marks.append(drop.unit)
		"token": tokens[drop.rank]+=1
		"stone": stones[drop.move-12]+=1
		"gear": store_item(drop.item)
		"essence": essence+=1
		_: return
	if track_haul:
		record(loot_name(drop),drop.get("count",1))

# The two coasts share the six gear sets, keeping saved item IDs stable.
const OUTER_SETS=[3,0,2,1,4,5]

func gear_region(chapter:int) -> int:
	return chapter if chapter<6 else OUTER_SETS[chapter-6]

func completed(index:int) -> bool:
	return index<unlocked or (index==CHAPTERS.size()-1 and cleared)

func complete():
	unlocked=maxi(unlocked,mini(stage+1,CHAPTERS.size()-1))
	wins+=1
	cleared=cleared or stage==CHAPTERS.size()-1

func roll_prize() -> Dictionary:
	var roll=rng.randi_range(1,100)
	for prize in PRIZES:
		roll-=prize.weight
		if roll>0:
			continue
		match prize.type:
			"coin": return {"type":"coin","count":20}
			"fusion": return {"type":"fusion"}
			"ore": return {"type":"ore","count":1}
			"pill": return {"type":"pill"}
			"stone": return {"type":"stone","move":12+rng.randi_range(0,stones.size()-1)}
			"gear": return {"type":"gear","item":roll_item(gear_region(unlocked)*4+rng.randi_range(0,2))}
			"token": return {"type":"token","rank":prize.rank}
	return {}

func draw_prizes(count:int) -> Array:
	if count not in [1,10] or coins<DRAW_COST*count:
		return []
	coins-=DRAW_COST*count
	var results=[]
	for i in count:
		var drop=roll_prize()
		collect(drop,false)
		results.append(drop)
	return results
