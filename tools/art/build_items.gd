extends SceneTree
## Vẽ icon 16×16 của vật phẩm, Bí Kỹ, phép, kiểu né (S9-06, S9-07), nguyên liệu và mặt kẻ địch (S10-07),
## loại nhiệm vụ (S11-02), vừa lưu game (S12-01), sách và công pháp (S12B), hiệu ứng trạng thái (S13) thành PNG
## trong art/ui/. Cách vẽ và bảng ký hiệu giống tools/art/build_star_chart.gd.
## Muốn sửa tay thì sửa thẳng file PNG và đừng chạy lại script này. Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_items.gd

const ArtPalette := preload("res://tools/art/art_palette.gd")
const PALETTE_PATH := "res://art/palette/main.gpl"
const FOLDER := "res://art/ui/"
const ICON_SIZE := 16
const DRAWING_SIZE := 14

## Ký hiệu trong hình → tên màu. Dấu chấm là trong suốt; viền tối quanh hình do script tự thêm.
const INKS: Dictionary[String, String] = {
	"W": "vai_4", "w": "vai_3", "v": "vai_2", "u": "vai_1",
	"B": "nuoc_5", "b": "nuoc_4", "n": "nuoc_3", "m": "nuoc_2",
	"S": "da_5", "s": "da_4", "d": "da_3", "k": "da_2",
	"G": "reu_5", "g": "reu_4",
	"F": "nguoi_3", "f": "nguoi_2", "h": "nguoi_1",
	"R": "son_2", "r": "son_1",
	"Y": "den_2", "y": "den_1", "o": "go_4", "O": "go_3",
	"P": "sen_2", "p": "sen_1",
}
## Mỗi icon 14×14. Hình đối xứng thì chỉ ghi nửa trái, bảy ký hiệu một dòng.
const ICONS: Dictionary[StringName, Array] = {
	# --- Vũ khí
	&"kiem": [
		"............WS", "...........WSS", "..........WSs.", ".........WSs..", "........WSs...",
		".......WSs....", "......WSs.....", ".y...WSs......", ".yy.WSs.......", "..yySs........",
		"..Oyy.........", ".OO.yy........", "RO............", "RR............",
	],
	&"dai_dao": [
		"........SSSS..", ".......SWWWSS.", "......SWWWWSS.", ".....SWWWWSS..", "....SWWWWSS...",
		"....WWWWSS....", "...SWWWSS.....", ".y.WWWSS......", ".yyWSSS.......", "..yySS........",
		".OOyyy........", "OOO..y........", "OO............", "R.............",
	],
	&"con": [
		"...........yy.", "..........yyyy", ".........ooyyy", "........oooyy.", ".......ooo....",
		"......ooO.....", ".....ooO......", "....ooO.......", "...ooO........", "..ooO.........",
		".yyO..........", "yyyy..........", "yyy...........", ".y............",
	],
	&"thuong": [
		"...........WWS", "..........WWSS", "..........WSS.", ".........RSs..", "........RRR...",
		".......ORR....", "......OO......", ".....OO.......", "....OO........", "...OO.........",
		"..OO..........", ".OO...........", "OO............", "O.............",
	],
	&"song_doan": [
		"WS..........SW", "SWS........SWS", ".SWS......SWS.", "..SWS....SWS..", "...SWS..SWS...",
		"....SWSSWS....", ".....SWWS.....", ".....SWWS.....", "...yySSSSyy...", "....yy..yy....",
		"...Oyy..yyO...", "..OO.y..y.OO..", ".OO........OO.", "RR..........RR",
	],
	&"tay_khong": [
		"..............", "....FF.FF.....", "...FFfFFfFF...", "...FFfFFfFFf..", "..FFFfFFfFFf..",
		".FFFFFFFFFFf..", ".FFFFFFFFFff..", ".hFFFFFFFFff..", "..hfFFFFFfh...", "...hfffffh....",
		"...wwwwwww....", "...wvwvwvw....", "...wwwwwww....", "..............",
	],
	# --- Giáp
	&"mu": [
		"......R", ".....RR", "......y", "....sSS", "...sSSS", "..sSSSS", "..sSSSS",
		"..ssSSS", ".dyyyyy", ".dd....", ".dd....", ".kd....", "..k....", ".......",
	],
	&"ao": [
		".......", "..vvw..", ".vwwww.", "vwwwwwv", "vwwwwwv", "vvwwwwv", ".v.wwww",
		"...wwww", "...yyyy", "...wwww", "..vwwwv", "..vwwwv", "..vvwwv", ".......",
	],
	&"ho_uyen": [
		"..............", "...ssSSss.....", "..sSSSSSSs....", "..syyyyyys....", "..sSSSSSSs....",
		"..sSSSSSSs....", "..syyyyyys....", "..sSSSSSSs....", "...dssssd.....", "...FFFFFFF....",
		"..FFFFFFFFf...", "..FFfFFfFFf...", "...ff.ff.ff...", "..............",
	],
	&"hai": [
		"..............", "....OOOOO.....", "....OoooO.....", "....OoooO.....", "....OoooO.....",
		"....OooooO....", "....yyyyyy....", "....OooooO....", "....OoooooOO..", "...OooooooooO.",
		"...OoooooooooO", "...kkkkkkkkkkk", "..............", "..............",
	],
	# --- Đồ đeo
	&"ngoc_boi": [
		"......R", "......R", "....yyy", "....GGg", "..GGGgg", ".GGg...", ".Gg....",
		".Gg....", ".GGg...", "..GGGgg", "....GGg", "......R", ".....RR", ".....R.",
	],
	&"phap_khi": [
		"...........yy.", "..........yOO.", ".........OO...", "........OO....", ".......OO.....",
		"......yy......", "....WWWy......", "...WWwW.......", "..WWwWw.......", ".WWwWw........",
		".WwWwW........", "WWwWw.........", "WwWw..........", "Ww............",
	],
	&"dinh_than_phu": [
		".......", "...yyyy", "...yyyy", "...yyrr", "...yyry", "...yrrr", "...yyry",
		"...yrrr", "...yyry", "...yryr", "...yyry", "...yyyy", "....yyy", ".......",
	],
	&"ho_tam_kinh": [
		"......R", "......R", "....yyy", "..yyBBB", ".yyBBbb", ".yBBbbb", ".yBbbbW",
		".yBbbWW", ".yBbbbb", ".yybbbb", "..yybbb", "....yyy", ".......", ".......",
	],
	# --- Phép
	&"chuong_tam_loi": [
		"........YYYY..", ".......YYYY...", "......YYYY....", ".....YYYY.....", "....YYYYYYY...",
		"......YYYY....", ".....YYYY.....", "....YYYY......", "...YYYYYY.....", ".....YYY......",
		"....YYY.......", "...YYY........", "..YY..........", ".Y............",
	],
	&"kim_quang": [
		"......Y", "......Y", ".Y..yyy", "..yyyYY", "..yYYYY", ".yYYWWW", ".yYYWWW",
		".yYYWWW", "..yYYWW", "..yYYYY", "...yYYY", "....yyY", ".Y...yy", "......Y",
	],
	&"hoi_xuan_an": [
		".......", "......G", ".....GG", ".....GG", "..G..GG", ".GGG.GG", ".GGGgGG",
		"..GGggg", "...Gggg", "....ggg", "......g", ".gg...g", "..gggwg", ".......",
	],
	&"su_tu_hong": [
		"..............", "..yyyy......Y.", ".yooooy..Y...Y", "yoWooWoy..Y..Y", "yooooooy..Y..Y",
		"yoOooOoy..Y..Y", "yorrrroy..Y..Y", "yorPProy..Y..Y", "yorrrroy..Y..Y", ".yooooy..Y...Y",
		"..yyyy......Y.", "...yy.........", "..............", "..............",
	],
	&"phe_huyet_trao": [
		"..R...R...R...", "..RR..RR..RR..", "..RR..RR..RR..", "...RR..RR..RR.", "...RR..RR..RR.",
		"...RRr.RRr.RR.", "....RR..RR..RR", "....RR..RR..RR", "....RR..RR..RR", "...rRR.rRR.RR.",
		"...RR..RR..RR.", "..rR..rR..rR..", "..R...R...R...", ".r...r...r....",
	],
	&"phi_tieu": [
		"......SS......", ".....sWS......", ".....sWS......", ".....sWS......", "SS...sWS....SS",
		"sWS...RR...SWs", ".sWS..OO..SWs.", "..sWS.OO.SWs..", "...sWROORWs...", "....sROORs....",
		".....OOOO.....", "....OO.OOO....", "....O...OO....", "..............",
	],
	&"an_than": [
		"..............", ".....mmmm.....", "....mnnnnm....", "...mnbbbbnm...", "...mbm..mbm...",
		"...mbbbbbbm...", "....mb..bm..b.", "..b..mnnm..bb.", ".bb.mnnnnm....", "...mnnbbnnm...",
		"..mnnb..bnnm..", "..mn.b..b.nm..", "....b.bb.b....", "..b....b...b..",
	],
	# --- Bí Kỹ
	&"ba_dao_tram": [
		".........SWWS.", "........SWWWS.", ".......SWWWS..", "......SWWWS...", ".....SWWWS....",
		"....yWWWS.....", "...OOySS......", "..OO...y......", ".OO...........", "..........Y...",
		"Y...Y....Y...Y", ".Y..YY..YY..Y.", "..YYYYYYYYYY..", "...yyyyyyyy...",
	],
	&"huyet_anh": [
		"R.........RR..", ".RR.....RRR...", "..RRR.RRRr....", "...RRRRRr.....", ".....RRRR..R..",
		"R..RRRr.RRR...", ".RRRRr..RRRR..", "..RRR.RRRr.RR.", "...RRRRRr...R.", "....RRRRR.....",
		"..RRRr.RRRR...", "RRRr.....RRR..", "Rr.........RR.", "r............r",
	],
	&"kim_cang_quyen": [
		"....yyyyyy....", "...yYYYYYYy...", "...yYyYyYYy...", "...yYyYyYYYy..", "...yYYYYYYYy..",
		"...yYYYYYYy...", "....yYYYYy....", ".....yyyy.....", "..............", "S..s......s..S",
		".S..ssssss..S.", "..S........S..", "...SSSSSSSS...", "..............",
	],
	&"phong_bo": [
		"..............", "..bbbb........", ".b....b..BB...", "......b.BBBB..", "BBBBBb..BBBB..",
		".........BB...", "..bbbb..BBBB..", ".......BBBBBB.", "BBBBB..BBBBB..", ".......BBBB...",
		"..bbb..BB.BB..", ".......BB..BB.", "......BB....BB", "..............",
	],
	&"luu_van": [
		"..........BB..", "........BBB...", "......BBBn....", ".....BBn....BB", "....BBn...BBB.",
		"...BBn..BBBn..", "...BB..BBn....", "...BB.BBn...BB", "...BBnBB..BBB.", "....BBBB.BBn..",
		".....BBBBBn...", "......BBBB....", ".........BB...", "..............",
	],
	# --- Tiêu hao, nguyên liệu, vật phẩm truyện
	&"dan_mau": [
		".......", ".......", "....GGG", "..GGGGG", "..GWWGG", ".GGWGGG", ".GGGGGG",
		".GGGGGg", ".GGGGgg", "..GGggg", "..ggggg", "....ggg", ".......", ".......",
	],
	&"dan_linh": [
		".......", ".......", "....BBB", "..BBBBB", "..BWWBB", ".BBWBBB", ".BBBBBB",
		".BBBBBn", ".BBBBnn", "..BBnnn", "..nnnnn", "....nnn", ".......", ".......",
	],
	&"dan_tay_tuy": [
		".......", ".......", "....PPP", "..PPPPP", "..PWWPP", ".PPWPPP", ".PPPPPP",
		".PPPPPp", ".PPPPpp", "..PPppp", "..ppppp", "....ppp", ".......", ".......",
	],
	&"tui": [
		".......", "...o.oo", "...oooo", "....RRR", "....ooo", "...oooo", "..ooooo",
		".ooooyy", ".oooyyy", ".oooyyy", ".Ooooyy", ".OOoooo", "..OOOOO", ".......",
	],
	&"nguyen_lieu": [
		"..............", "......SS......", ".....SWWs.....", "....SWWSSs....", "...SWWSSSsd...",
		"..SWWSSSSsd...", "..SSSSSSssd.S.", "..sSSSSssdd.SS", "...ssSssdd.SWs", "..S.ssddd..Sss",
		".SWs.dkk...ssd", ".Sssd.......d.", "..sd..........", "..............",
	],
	&"vat_truyen": [
		"..............", ".yy........yy.", ".yOwwwwwwwwOy.", "..wwwwwwwwww..", "..wuuuuwuuww..",
		"..wwwwwwwwww..", "..wuuwuuuuww..", "..wwwwwwwwww..", "..wuuuuuwRRw..", "..wwwwwwwRRw..",
		"..wwwwwwwwww..", ".yOwwwwwwwwOy.", ".yy........yy.", "..............",
	],
	&"dan_kim_cuong": [
		".......", ".......", "....YYY", "..YYYYY", "..YWWYY", ".YYWYYY", ".YYYYYY",
		".YYYYYy", ".YYYYyy", "..YYyyy", "..yyyyy", "....yyy", ".......", ".......",
	],
	&"dan_khinh_than": [
		".......", ".......", "....WWW", "..WWWWW", "..WSSWW", ".WWSWWW", ".WWWWWW",
		".WWWWWw", ".WWWWww", "..WWwww", "..wwwww", "....vvv", ".......", ".......",
	],
	&"dan_khang_hoa": [
		".......", ".......", "....RRR", "..RRRRR", "..RWWRR", ".RRWRRR", ".RRRRRR",
		".RRRRRr", ".RRRRrr", "..RRrrr", "..rrrrr", "....rrr", ".......", ".......",
	],
	&"duoc_dan": [
		".......", "......G", "...G.GG", "...GGGG", "....GGg", "..wwwww", "..wWWWW",
		"..wWWWW", "..wWWRR", "..wWWRR", "..wWWWW", "..wvvvv", "..uuuuu", ".......",
	],
	&"cuong_hoa_thach": [
		".......", "......S", "....sSS", "...sSSS", "..sSSYY", "..sSYYS", "..sSYSS",
		"..dSYYY", "..dsssY", "..dssYY", "...dsss", "....dds", "......k", ".......",
	],
	&"yeu_dan": [
		".......", "......P", ".....PP", "...p.PP", "...pPPP", "..ppPPP", "..pPPWW",
		"..pPWWP", "..pPWPP", "..pPPPP", "..ppPPP", "...pppp", ".....pp", ".......",
	],
	&"linh_chi": [
		".......", ".......", "....RRR", "..RRRRY", ".RRRYYR", "RRRYRRR", "RRYRRRR",
		"rrrrrrr", ".ooyyyy", ".....oo", ".....oo", ".....oO", "....ooO", ".......",
	],
	&"huyet_sam": [
		".....G.", "....GGG", ".....GG", "......G", ".....RR", "...RRRR", "..RRRrR",
		".RR.RRR", ".R..RrR", "....RRR", "...RRrR", "...RR.R", "..RR...", "..R....",
	],
	&"tay_tuy_thao": [
		"......P", "....PPP", "....PPY", "..P..PP", ".PPP..G", "..PG..G", "...GG.G",
		"....GGG", "..G..GG", "...GGGG", "....GGG", ".....GG", "......g", "......g",
	],
	&"hon_thach": [
		".......", "......B", ".....BB", "....BBW", "...BBWW", "..BBWBB", "..BbBBB",
		"..bbBbb", "..nbbbb", "...nbbn", "....nnb", ".....nm", "......m", ".......",
	],
	&"linh_lo": [
		"......B", "......B", ".....BB", ".....BW", "....BBW", "...BBWB", "...BBWB",
		"..BBBBB", "..BBBbb", "..BBbbb", "..bbbbb", "...bbbn", "....nnn", ".......",
	],
	&"linh_qua_tu": [
		"......g", "...GG.g", "..GGGgg", "......o", "....yyY", "...yYYY", "..yYYWW",
		"..yYWWY", "..yYWYY", "..yYYYY", "..oyYYY", "...oyyy", "....ooo", ".......",
	],
	&"tinh_hach": [
		".......", "....mmm", "..mmnnn", ".mnnbbb", ".mnbbBB", "mnbbBWW", "mnbBWYY",
		"mnbBWYY", "mnbbBWW", ".mnbbBB", ".mnnbbb", "..mmnnn", "....mmm", ".......",
	],
	# --- Mặt kẻ địch trong Vạn Thú Lục (S10-06)
	&"thuy_tac": [
		".......", "...RRRR", "..RRRRR", ".RRRRRR", ".rrrrrr", ".FFFFFF", ".FkkkFF",
		".FFkWFF", ".FFFFFh", ".fFFFFh", "..fFrrr", "...fFFF", "..nnnnn", ".nnbbbb",
	],
	&"thuy_tac_tinh_anh": [
		"......Y", "...YYYY", "..YYYYY", ".YYYYYY", ".yyyyyy", ".FFFFFF", ".FkkkFF",
		".rFkWFF", ".FrFFFh", ".fkFFFh", "..kkrrr", "..kkkkk", "..ppkkk", ".ppPPPP",
	],
	&"thuy_quy": [
		".......", "....uuu", "..uuvvv", ".uuvvvv", ".uvvvvv", "uuvGGGv", "uvGGGGG",
		"uvGkkGG", "uvGkBGG", "uuGGGGG", ".uvGGkk", ".uv.GGG", "u.v..ng", "..u.n.n",
	],
	&"linh_chap_phap": [
		"......R", ".....RR", "....SSS", "..sSSSS", ".sSSSSS", ".sSSSyy", ".ddddyy",
		".dFFFFF", ".dFkkFF", ".dFFWFF", ".dfFFFh", "..dfFFr", "...ssss", ".SSWWWW",
	],
	&"linh_chap_phap_tinh_anh": [
		"......R", ".....RR", "....YYY", "..yYYYY", ".yYYYYY", ".yYYYyy", ".mmmmyy",
		".mFFFFF", ".mFkkFF", ".mFFRFF", ".mfFFFh", "..mfFFr", "...yyyy", ".YYRRRR",
	],
	&"lau_lang": [
		"O......", "OO.....", "OoO....", ".OoO..o", ".OOoooo", ".OOOooo", "OOkkOoo",
		"OOYYkOo", ".OOOoow", "..OOoww", "...Ooww", "...Oowk", "....rkk", "....W.r",
	],
	&"lau_lang_tinh_anh": [
		"d......", "dd.....", "dSd....", ".dSd..S", ".ddSSSS", ".dddSSS", "ddkkdSS",
		"ddRRkdS", ".dddSSW", "..ddSWW", "...dSWW", "...dSWk", "....rkk", "....W.r",
	],
	&"doc_thiem": [
		"..gg...", ".gYYg..", ".gYkg..", ".gYYg.g", "ggggGGG", "gGGGGGG", "gGpGGGG",
		"gGGGGGk", "gGGGGGG", "rrrrrrr", ".rwwwww", "..wWWWW", "..wwWWW", "....www",
	],
	&"doc_thiem_tinh_anh": [
		"..pp...", ".pYYp..", ".pYkp..", ".pYYp.p", "ppppPPP", "pPPPPPP", "pPYPPPP",
		"pPPPPPk", "pPPPPPP", "rrrrrrr", ".rwwwww", "..wWWWW", "..wwWWW", "....www",
	],
	&"thuy_mang": [
		".......", ".....mm", "...mmnn", "..mnnnb", "R.nnnbb", "RRnnnnb", ".RkkBnn",
		"RrnkYnn", ".Rnnnnn", "..rnnnn", "...nnnn", "...wrrr", "...W.ww", "...W...",
	],
	&"thuy_mang_tinh_anh": [
		".......", ".....kk", "...kkdd", "..kddds", "Y.dddss", "YYdddds", ".YkkRdd",
		"YydkYdd", ".Yddddd", "..ydddd", "...dddd", "...wyyy", "...W.ww", "...W...",
	],
	&"thuy_quy_tinh_anh": [
		".......", "....kkk", "..kkrrr", ".kkrrrr", ".krrrrr", "kkrBBBr", "krBBBBB",
		"krBkkBB", "krBkRBB", "kkBBBBB", ".krBBkk", ".kr.BBB", "k.r..bR", "..k.b.b",
	],
	&"ha_ba": [
		"S......", "SS...nn", ".SSnnnn", "..nnbbb", ".nnbbbb", ".nbYYbb", ".nbYRbb",
		"nnbbbbb", "nnbbbbn", ".nbrrrr", ".nbrWrW", "..nbrrr", "...nnbb", "....nnn",
	],
	# --- Loại nhiệm vụ
	&"nhiem_vu_chinh": [
		".......", "..rrrrr", ".rRRRRR", ".rRYYYY", ".rRYYrr", ".rRYrYY", ".rRYrrr",
		".rRYrYY", ".rRYrrr", ".rRYYrY", ".rRYYrY", ".rRYYYY", ".rRRRRR", "..rrrrr",
	],
	&"nhiem_vu_phu": [
		"..............", ".OooooooooooO.", ".OwwwwwwwwwwO.", "..WWWWWWWWWW..", "..WuuuuuuuWW..",
		"..WWWWWWWWWW..", "..WuuuuuWWWW..", "..WWWWWWWWWW..", "..WuuuuuuWWW..", "..WWWWWWWRRW..",
		"..WWWWWWWRRW..", ".OwwwwwwwwwwO.", ".OooooooooooO.", "..............",
	],
	&"nhiem_vu_huynh_de": [
		"..............", "..kkk....kkk..", ".kkkkk..kkkkk.", ".kFFFk..kFFFk.", ".FFFFF..FFFFF.",
		".fFFFf..fFFFf.", "..fff....fff..", ".rRRRr..nbbbn.", "rRRRRRFFbbbbbn", "rRRRRFFFFbbbbn",
		"rRRRRRFFbbbbbn", "rRyyyRrnbyyybn", "rRRRRRrnbbbbbn", ".rRRRr..nbbbn.",
	],
	# --- Sách công pháp: Võ Phổ, Pháp Quyển, Tâm Quyết (S12B)
	&"vo_pho": [
		"..RRRRRRRRRR..", "..RRRRRRRRrR..", "..RWWWWRRRyR..", "..RWkkWRRRrR..", "..RWkkWRRRrR..",
		"..RWkkWRRRyR..", "..RWkkWRRRrR..", "..RWWWWRRRrR..", "..RRRRRRRRyR..", "..RRRRRRRRrR..",
		"..RRRRRRRRrR..", "..RRRRRRRRyR..", "..rwwwwwwwwr..", "..rrrrrrrrrr..",
	],
	&"phap_quyen": [
		"..oooooooooo..", ".oobbbbbbbboo.", "..obbbbbbbbo..", "...WWWWWWWW...", "...WwYYYYwW...",
		"...WYRRRRYW...", "...WYRWWRYW...", "...WYRWWRYW...", "...WYRRRRYW...", "...WwYYYYwW...",
		"...WWWWWWWW...", "..onnnnnnnno..", ".oonnnnnnnnoo.", "..oooooooooo..",
	],
	&"tam_quyet": [
		"..GGGGGGGGGG..", "..GGGGGGGGgG..", "..GGGGGGGGyG..", "..GGGWWGGGgG..", "..GGWWWWGGgG..",
		"..GWWkkWWGyG..", "..GWWkkWWGgG..", "..GGWWWWGGgG..", "..GGGWWGGGyG..", "..GGGGGGGGgG..",
		"..GGGGGGGGgG..", "..GGGGGGGGyG..", "..gwwwwwwwwg..", "..gggggggggg..",
	],
	# --- Sáu Bí Kỹ, ba phép, bốn tâm pháp của S12B
	&"nghich_trieu": [
		"......WS......", "......WS......", "..bb..WS..bb..", ".bB...WS...Bb.", "bB....WS....Bb",
		"bB....WS....Bb", "bB....WS....Bb", "bBB...WS...BBb", ".bB...WS...Bb.", ".bBB.yyyy.BBb.",
		"..bB.yyyy.Bb..", "...b..OO..b...", "......OO......", "......RR......",
	],
	&"xuat_phong": [
		"..............", ".BBBB.........", "...BBBB.......", ".....WBBB.....", "......WWBB....",
		".......WWB..B.", "BBB....WWB..BB", "..BBB..WWB..WB", "....WB.WWB..WB", ".....WBWB..WB.",
		".....WBB...WB.", "....WBB...WB..", "..BBB...WBB...", ".......BB.....",
	],
	&"liet_dia": [
		"............SS", "..........SSS.", "........SSWS..", "......SSWSS...", "......WWSS....",
		".......SS.....", "..............", "y....yy....y..", ".yYyyYYyyyYy..", "oOOyYOOyYOOoO.",
		"OokOkyYykOkOOo", ".OOkkOykkkOOO.", "..OOOkkOOOO...", "....OOOO......",
	],
	&"quyen_lang": [
		"....bbbbbb....", "..bbBBBBBBbb..", ".bBB......BBb.", "bB...bbbb...Bb", "bB..bBBBBb..Bb",
		"bB.bB....Bb.Bb", "bB.bB.SS.Bb.Bb", "bB.bB.SS...bB.", "bB..bB....bB..", "bBb..bBBBBb...",
		".bB...bbbb....", "..bBB.......SS", "...bbBBBBBSSS.", ".....bbbbbSS..",
	],
	&"lac_nham": [
		".....yyyy.....", ".....yyyy.....", "......oo......", "......oo......", "Y.....oo.....Y",
		".Y....oo....Y.", "......oo......", ".....yyyy.....", "..Y..yyyy..Y..", "...YYYYYYYY...",
		".sSSsYYYYsSSs.", "sSSssdYYdsSSSs", ".ddsddkkddsdd.", "...dd....dd...",
	],
	&"bat_phuong": [
		"yy..........yy", "yyo...bb...oyy", "..oo.BBBB.oo..", "...oo....oo...", "....oo..oo....",
		".bB..oooo..Bb.", ".bB...oo...Bb.", ".bB...oo...Bb.", ".bB..oooo..Bb.", "....oo..oo....",
		"...oo....oo...", "..oo.BBBB.oo..", "yyo...bb...oyy", "yy..........yy",
	],
	&"ngu_kiem": [
		"......YY......", "......YY......", "..Y...YY...Y..", "..YY..YY..YY..", "..YY..YY..YY..",
		"..YY..YY..YY..", "..YY..YY..YY..", "..YY..YY..YY..", "..YY.yyyy.YY..", ".yyyy.OO.yyyy.",
		"..OO..OO..OO..", "..OO......OO..", "bb..bbbbbb..bb", "..bbb....bbb..",
	],
	&"don_tho": [
		"......kk......", ".....kkkk.....", ".....kFFk.....", ".....kFFk.....", "....nnnnnn....",
		"...nnbbbbnn...", "...nbbbbbbn...", "...nbbbbbbn...", ".OOnbbbbbbnOO.", "OooOnbbbbnOooO",
		"oooOOOOOOOOooo", ".OooooooooooO.", "..OOoooooOOO..", "....OOOOOO....",
	],
	&"phuc_dia": [
		"...yyyyyyyy...", "...yYYRRYYy...", "...yYRRRRYy...", "...yYYRRYYy...", "...yYRRRRYy...",
		"...yYYRRYYy...", "...yYRYYRYy...", "...yYYYYYYy...", "OOOyYYRRYYyOOO", "oooOOOOOOOOooo",
		"OooooooooooooO", ".R..oOooOo..R.", "RYR..R..R..RYR", ".R...YRRY...R.",
	],
	&"tuy_phong": [
		"..............", "....BBBB......", "...B....B.....", "........B..GG.", "BBBBBBBB..GGGg",
		".........GGgGg", "........GGgGg.", "BBBBBB.GGgGg..", "......GGgGg...", ".....GGGgg....",
		"BBBB.gGgg.....", "....Bgg.......", "...Bg.........", "..B...........",
	],
	&"ban_thach": [
		".......", "......S", ".....SS", ".....SS", "....SSs", "....Sss", "...SSss",
		"..SSssd", "..Sssdd", ".SSsddd", ".Sssddd", "SSssddd", "Sssdddk", "kkkkkkk",
	],
	&"tich_van": [
		"..............", ".....WWWW.....", "....WWWWWW....", "..WWWWWWWWWW..", ".WWWWBBWWWWWW.",
		".WWWBWWBWWBWW.", "WWWWWWWBWWWBWW", "WWBWWWBBWWWBWW", ".BBBWBBBBWBBB.", "..bbbbbbbbbb..",
		".....Y..Y.....", "....Y..Y......", "...YY.YY......", "....Y..Y......",
	],
	&"nhien_huyet": [
		"......R.......", "......RR......", "...R..RRR.....", "...RR.RyRR..R.", "..RRR.RyyR.RR.",
		"..RyRRRyYyRRR.", ".RRyyRyyYYyyR.", ".RyYyyyYYYYyRR", ".RyYYYYYYYYyR.", ".RRyYYrrYYyRR.",
		"..RyYrrrrYyR..", "..RRyrrrryRR..", "...RRRrrRRR...", ".....RRRR.....",
	],
	# --- Hiệu ứng trạng thái (S13)
	&"pha_giap": [
		"..............", ".yyyyyy.yyyyy.", ".ySSSSy.ySSSy.", ".ySSSSSy.ySSy.", ".ySSSSSy.ySSy.",
		".ySSSSy.ySSSy.", ".ySSSy.ySSSSy.", ".ySSSSy.ySSsy.", "..ySSSSy.ysy..", "..ySSSy.yssy..",
		"...ySSSy.yy...", "....ySy.yy....", ".....y.yy.....", "..............",
	],
	&"trung_doc": [
		".......", "...ggGG", "..gGGGG", ".gGGGGG", ".gGGGGG",
		".gGuuGG", ".gGuuGG", ".gGGGGu", "..gGGGG", "...gGGG",
		"...gGuG", "...gGuG", "....ggg", ".......",
	],
	&"han_bang": [
		"......B", "...b..B", "....b.B", ".b...bB", "..b...B",
		"b..b..B", ".bBBBBB", ".bBBBBB", "b..b..B", "..b...B",
		".b...bB", "....b.B", "...b..B", "......B",
	],
	&"thieu_dot": [
		"......R.......", "......RR......", ".....RRR......", "..R..RRyR.....", "..RR.RyyR..R..",
		".RRRRRyyRR.RR.", ".RyRRyyyyRRRR.", "RRyyRyYyyyRyRR", "RyyyyyYYyyyyyR", "RyyyYYYYYyyyyR",
		"RyyYYYYYYYyyyR", ".RyyYYYYYYyyR.", "..RRyyYYyyRR..", "....RRRRRR....",
	],
	&"chan_dong": [
		"..............", "..W...oo...W..", ".W...oooo...W.", ".W..oOoooo..W.", "W...oOOooo...W",
		"W....oOOo....W", "......OO......", "..............", "sssss...ssssss", "SSSSSs.sSSSSSS",
		"dddddd..dddddd", ".ddddd..ddddd.", "...dddd..dd...", "..............",
	],
	&"chay_mau": [
		".......", "......R", "......R", ".....RR", ".....RR",
		"....RRr", "....Rrr", "...RRrr", "...Rrrr", "..RRrrr",
		"..Rrrrr", "..RRrrr", "...RRrr", "....RRR",
	],
	# --- Vừa lưu game: ngọc giản
	&"luu": [
		".....yy", "...yyGG", "...yGGG", "...yGuu", "...yGGG", "...yGuu", "...yGGG", "...yGuu",
		"...yGGG", "...yyGG", ".....yy", "......R", ".....RR", ".....R.",
	],
	# --- Kiểu né theo tải trọng
	&"ne_nhanh": [
		"..............", "..........WW..", ".......WWWWW..", ".....WWWWwW...", "...WWWWwWW....",
		"..WWWwWWW.....", "..WWwWWWW.....", ".WWwWWWW......", ".WwWWWW.......", ".wWWWw........",
		".wWw..........", "w.............", "w.............", "..............",
	],
	&"ne_thuong": [
		"..............", "....OOOO......", "....OooO......", "....OooO......", "....OooO......",
		"....OooO......", "....OoooO.....", "....OooooOO...", "....OooooooOO.", "....OoooooooO.",
		"....OOOOOOOOO.", "..............", "..............", "..............",
	],
	&"ne_nang": [
		".......", ".....ss", "....sdd", "....s..", "....s..", "...ssss", "..sSSSS",
		"..sSSSS", ".sSSSSS", ".sSSSSS", "sSSSSSS", "ddddddd", ".......", ".......",
	],
	&"qua_tai": [
		"......R", ".....RR", ".....RY", "....RRY", "....RYY", "...RRYr", "...RYYr",
		"..RRYYr", "..RYYYr", ".RRYYYY", ".RYYYYr", "RRYYYYY", "RRRRRRR", ".......",
	],
}

var _palette := ArtPalette.new()


func _initialize() -> void:
	if not _palette.load_gpl(PALETTE_PATH):
		quit(1)
		return
	for icon: StringName in ICONS:
		var image := _draw_icon(icon)
		var error := image.save_png("%sicon_%s.png" % [FOLDER, icon])
		if error != OK:
			push_error("Không ghi được icon_%s.png: %s" % [icon, error_string(error)])
	print("Đã vẽ %d icon vào %s" % [ICONS.size(), FOLDER])
	quit()


func _draw_icon(icon: StringName) -> Image:
	var rows: Array = ICONS[icon]
	if rows.size() != DRAWING_SIZE:
		push_error("%s có %d dòng" % [icon, rows.size()])
	var image := Image.create_empty(ICON_SIZE, ICON_SIZE, false, Image.FORMAT_RGBA8)
	for y: int in rows.size():
		var row: String = rows[y]
		if row.length() * 2 == DRAWING_SIZE:
			row += row.reverse()
		if row.length() != DRAWING_SIZE:
			push_error("%s, dòng %d dài %d" % [icon, y, row.length()])
		for x: int in row.length():
			if row[x] != ".":
				image.set_pixel(x + 1, y + 1, _palette.color(INKS[row[x]]))
	# Viền tối quanh hình
	var shape := image.duplicate() as Image
	for y: int in ICON_SIZE:
		for x: int in ICON_SIZE:
			if shape.get_pixel(x, y).a == 0.0 and _touches(shape, x, y):
				image.set_pixel(x, y, _palette.color("toc_1"))
	return image


## Có điểm nào kề bên (trên, dưới, trái, phải) đã tô không.
func _touches(shape: Image, x: int, y: int) -> bool:
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var near := Vector2i(x, y) + step
		if Rect2i(0, 0, ICON_SIZE, ICON_SIZE).has_point(near) and shape.get_pixelv(near).a > 0.0:
			return true
	return false
