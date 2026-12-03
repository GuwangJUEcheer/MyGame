package com.mxw.common
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.ImgManager;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.VersionManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ImgType;
   import flash.display.BitmapData;
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   
   public class ImgUtil extends EventDispatcher
   {
      
      public static var worldMapObj:Object;
      
      private static var dicPathToImg:Dictionary = new Dictionary();
      
      public static var ALL_IMG_URLS:Object = {
         "Map0":"Map0/#{imgName}",
         "Map1":"Map1/#{imgName}",
         "Map2":"Map2/#{imgName}",
         "Map3":"Map3/#{imgName}",
         "Map4":"Map4/#{imgName}",
         "Map5":"Map5/#{imgName}",
         "Map6":"Map6/#{imgName}",
         "Map7":"Map7/#{imgName}",
         "Map8":"Map8/#{imgName}",
         "Map9":"Map9/#{imgName}",
         "Tile":"Tile/#{imgName}",
         "Obj":"Obj/#{imgName}",
         "Back":"Back/#{imgName}",
         "Mob":"Mob/#{imgName}",
         "Npc":"Npc/#{imgName}",
         "Quest":"Quest/#{imgName}",
         "Etc":"Etc/#{imgName}",
         "M_Char":"M_Char/#{imgName}",
         "Pet":"Pet/#{imgName}",
         "PetCfg":"Pet/#{imgName}",
         "Box":"Box/#{imgName}",
         "ZhuangBei":"ZhuangBei/#{imgName}",
         "EquipA":"ZhuangBei/#{imgName}",
         "EquipB":"ZhuangBei/#{imgName}",
         "EquipC":"ZhuangBei/#{imgName}",
         "EquipD":"ZhuangBei/#{imgName}",
         "EquipE":"ZhuangBei/#{imgName}",
         "EquipF":"ZhuangBei/#{imgName}",
         "EquipG":"ZhuangBei/#{imgName}",
         "EquipH":"ZhuangBei/#{imgName}",
         "EquipI":"ZhuangBei/#{imgName}",
         "EquipJ":"ZhuangBei/#{imgName}",
         "EquipK":"ZhuangBei/#{imgName}",
         "EquipL":"ZhuangBei/#{imgName}",
         "PetA":"ZhuangBei/#{imgName}",
         "PetB":"ZhuangBei/#{imgName}",
         "PetC":"ZhuangBei/#{imgName}",
         "PetD":"ZhuangBei/#{imgName}",
         "XiaoHao":"XiaoHao/#{imgName}",
         "XiaoHaoHp":"XiaoHao/#{imgName}",
         "XiaoHaoMp":"XiaoHao/#{imgName}",
         "XiaoHaoHuoli":"XiaoHao/#{imgName}",
         "JiNengShu":"JiNengShu/#{imgName}",
         "JinengShuPlayer":"JinengShu/#{imgName}",
         "JiNengShuPet":"JinengShu/#{imgName}",
         "JiNengCanJuan":"JiNengCanJuan/#{imgName}",
         "JiNengCanJuanPlayer":"JiNengCanJuan/#{imgName}",
         "JiNengCanJuanPet":"JiNengCanJuan/#{imgName}",
         "RenWuWuPin":"RenWuWuPin/#{imgName}",
         "LiBao":"LiBao/#{imgName}",
         "CaiLiao":"CaiLiao/#{imgName}",
         "BaoShi":"BaoShi/#{imgName}",
         "SheLiZi":"SheLiZi/#{imgName}",
         "ShenQi":"ShenQi/#{imgName}",
         "TeShuWuPin":"TeShuWuPin/#{imgName}",
         "FuZhuWuPin":"FuZhuWuPin/#{imgName}",
         "BuffWuPin":"BuffWuPin/#{imgName}",
         "HunJie":"HunJie/#{imgName}",
         "LingQi":"LingQi/#{imgName}",
         "RenJu":"RenJu/#{imgName}",
         "Tutor":"Tutor/#{imgName}",
         "Afterimage":"Afterimage/#{imgName}",
         "Skill":"Skill/#{imgName}",
         "String":"String/#{imgName}",
         "Copy":"Copy/#{imgName}",
         "Mai":"Mai/#{imgName}",
         "ChengJiu":"ChengJiu/#{imgName}",
         "Gift":"Gift/#{imgName}",
         "GongGao":"GongGao/#{imgName}",
         "BangHui":"BangHui/#{imgName}",
         "Buff":"Buff/#{imgName}",
         "JinghuaCost":"JinghuaCost/#{imgName}",
         "Card":"Card/#{imgName}",
         "XiuXing":"XiuXing/#{imgName}",
         "Pve":"Pve/#{imgName}",
         "Pvp":"Pvp/#{imgName}",
         "UIBmp":"UIBmp/#{imgName}",
         "CzHuodong":"CzHuodong/#{imgName}",
         "BuffHeCheng":"BuffHeCheng/#{imgName}",
         "Spirit":"Spirit/#{imgName}",
         "Vip":"Vip/#{imgName}",
         "War":"War/#{imgName}",
         "BaoXiang":"BaoXiang/#{imgName}",
         "War3V3":"War3V3/#{imgName}",
         "Huodong":"Huodong/#{imgName}",
         "Pk":"Pk/#{imgName}",
         "WarWorldcup":"WarWorldcup/#{imgName}",
         "Pvp":"Pvp/#{imgName}",
         "ReturnActivity":"ReturnActivity/#{imgName}",
         "MuyeBattle":"MuyeBattle/#{imgName}",
         "Marry":"Marry/#{imgName}",
         "Mixin":"Mixin/#{imgName}",
         "Huoyuedu":"Huoyuedu/#{imgName}",
         "LocalPk":"LocalPk/#{imgName}"
      };
      
      public static var _dicWorldBmd:Dictionary = new Dictionary();
      
      public function ImgUtil()
      {
         super();
      }
      
      public static function getSkillBookNumNameFromJobId(param1:int) : String
      {
         var _loc2_:String = null;
         if(param1 == 0)
         {
            _loc2_ = "000";
         }
         else
         {
            _loc2_ = param1.toString();
         }
         return _loc2_;
      }
      
      public static function getSkillSetId(param1:int) : String
      {
         var _loc2_:String = getSkillNumName(param1);
         return _loc2_.substring(0,_loc2_.length - 4);
      }
      
      public static function getNpcNumName(param1:int) : String
      {
         return lpad(param1,8,"0");
      }
      
      public static function getInstance() : ImgUtil
      {
         return InstanceManager.createSingletonInstance(ImgUtil);
      }
      
      public static function getSkillSetIdFromJobId(param1:int) : String
      {
         return param1 == 0 ? "000" : param1.toString();
      }
      
      public static function getImg(param1:String, param2:*, param3:Boolean = true) : Object
      {
         var path:String = null;
         var aryPath:Array = null;
         var ba:ByteArray = null;
         var type:String = param1;
         var id:* = param2;
         var toLoad:Boolean = param3;
         if(!type || id == null || id < 0)
         {
            return null;
         }
         path = ImgUtil.getImgPath(type,id);
         if(dicPathToImg[path])
         {
            return dicPathToImg[path];
         }
         aryPath = path.split("/");
         ba = ObjectAccessor.getFromObject(ImgManager.getInstance().data,aryPath) as ByteArray;
         if(ba)
         {
            try
            {
               ba.uncompress();
            }
            catch(error:Error)
            {
               ba = ObjectAccessor.getFromObject(ImgManager.getInstance().data,path.split("/")) as ByteArray;
            }
            ba.position = 0;
            if(ImgType.memorySave(type))
            {
               dicPathToImg[path] = ba.readObject();
               return dicPathToImg[path];
            }
            return ba.readObject();
         }
         return null;
      }
      
      private static function getImgPath(param1:String, param2:*) : String
      {
         if(param1 == "Map")
         {
            param1 = "Map" + lpad(param2,9).charAt(0);
         }
         var _loc3_:String = ALL_IMG_URLS[param1];
         var _loc4_:Object = {};
         _loc4_.imgName = getImgName(param1,param2);
         return Util.format(_loc3_,_loc4_);
      }
      
      public static function getItemSetId(param1:int) : String
      {
         var _loc2_:String = getItemNumName(param1);
         return _loc2_.substring(0,4);
      }
      
      public static function getSkillNumName(param1:int) : String
      {
         var _loc2_:String = null;
         if(param1 < 10000)
         {
            _loc2_ = lpad(param1,7,"0");
         }
         else
         {
            _loc2_ = param1.toString();
         }
         return _loc2_;
      }
      
      private static function getBmdFromClassName(param1:String) : BitmapData
      {
         var classDefined:Class = null;
         var classname:String = param1;
         if(!_dicWorldBmd[classname])
         {
            classDefined = ApplicationDomain.currentDomain.getDefinition(classname) as Class;
            try
            {
               _dicWorldBmd[classname] = new classDefined(0,0) as BitmapData;
            }
            catch(error:Error)
            {
               return null;
            }
         }
         return _dicWorldBmd[classname];
      }
      
      public static function lpad(param1:int, param2:int, param3:String = "0") : String
      {
         var _loc4_:String = param1;
         var _loc5_:int = _loc4_.length;
         if(_loc5_ < param2)
         {
            _loc4_ = new Array(param2 - _loc5_ + 1).join(param3) + _loc4_;
         }
         return _loc4_;
      }
      
      public static function getFullSwfName(param1:String) : String
      {
         var _loc2_:String = Config.SWF_PATH_HEAD + param1.split("_")[0] + "/" + param1 + ".swf";
         if(!Config.hasLauncherResourceProxy() && Config.PROXY_RES_URL != null && Config.PROXY_RES_URL.length > 0)
         {
            return Config.buildProxyUrl("swf/" + param1.split("_")[0] + "/" + param1 + ".swf") + "&v=" + VersionManager.getInstance().getVersion(_loc2_);
         }
         return _loc2_ + "?v=" + VersionManager.getInstance().getVersion(_loc2_);
      }
      
      public static function getWorldMapFront() : BitmapData
      {
         return getBmdFromClassName("WorldMap_front");
      }
      
      public static function getWorldMapBack() : BitmapData
      {
         return getBmdFromClassName("WorldMap_back");
      }
      
      public static function getMap4Link(param1:int) : int
      {
         var _loc2_:String = lpad(param1,9);
         var _loc3_:int = int(parseInt(_loc2_.substr(1,3)));
         var _loc4_:String = "4";
         var _loc5_:int = Math.floor((_loc3_ - 1) / 4) * 4 + 1;
         var _loc6_:int = int(parseInt(_loc2_.substr(4,2)));
         var _loc7_:int = 1;
         _loc4_ += lpad(_loc5_,3);
         _loc4_ += lpad(_loc6_,2);
         _loc4_ += lpad(_loc7_,3);
         return parseInt(_loc4_);
      }
      
      public static function getSkillIdFromNumName(param1:String) : int
      {
         return parseInt(param1);
      }
      
      public static function getItemNumName(param1:int) : String
      {
         return lpad(param1,8,"0");
      }
      
      public static function getImgName(param1:String, param2:*) : String
      {
         var _loc3_:String = null;
         switch(param1)
         {
            case "Tile":
            case "Obj":
            case "Back":
            case "Copy":
            case "Pvp":
               _loc3_ = param2 as String;
               break;
            case "Map0":
            case "Map1":
            case "Map2":
            case "Map3":
            case "Map4":
            case "Map5":
            case "Map6":
            case "Map7":
            case "Map8":
            case "Map9":
               _loc3_ = lpad(param2,9);
               break;
            case "M_Char":
            case "Pet":
            case "Afterimage":
               if(param2 == "hit")
               {
                  _loc3_ = param2;
               }
               else
               {
                  _loc3_ = lpad(param2,8);
               }
               break;
            case "Npc":
               _loc3_ = lpad(param2,8);
               break;
            case "Mob":
               _loc3_ = lpad(param2,7);
               break;
            case "Skill":
            case "String":
            case "Quest":
            case "Etc":
            case "Box":
            case "Mai":
            case "ChengJiu":
            case "Gift":
            case "GongGao":
            case "PetCfg":
            case "BangHui":
            case "Buff":
            case "Card":
            case "JinghuaCost":
            case "Pve":
            case "XiuXing":
            case "UIBmp":
            case "CzHuodong":
            case "BuffHeCheng":
            case "Spirit":
            case "Vip":
            case "War":
            case "BaoXiang":
            case "War3V3":
            case "Tutor":
            case "Huodong":
            case "Pk":
            case "WarWorldcup":
            case "Pvp":
            case "ReturnActivity":
            case "MuyeBattle":
            case "Marry":
            case "Mixin":
            case "Huoyuedu":
            case "LocalPk":
               _loc3_ = param2 + "";
               break;
            case "ZhuangBei":
            case "EquipA":
            case "EquipB":
            case "EquipC":
            case "EquipD":
            case "EquipE":
            case "EquipF":
            case "EquipG":
            case "EquipH":
            case "EquipI":
            case "EquipJ":
            case "EquipK":
            case "EquipL":
            case "PetA":
            case "PetB":
            case "PetC":
            case "PetD":
            case "XiaoHao":
            case "XiaoHaoHp":
            case "XiaoHaoMp":
            case "XiaoHaoHuoli":
            case "JiNengShu":
            case "JinengShuPlayer":
            case "JiNengShuPet":
            case "JiNengCanJuan":
            case "JiNengCanJuanPlayer":
            case "JiNengCanJuanPet":
            case "RenWuWuPin":
            case "LiBao":
            case "CaiLiao":
            case "BaoShi":
            case "SheLiZi":
            case "ShenQi":
            case "TeShuWuPin":
            case "FuZhuWuPin":
            case "BuffWuPin":
            case "HunJie":
            case "LingQi":
            case "RenJu":
               _loc3_ = lpad(param2,8);
         }
         return _loc3_;
      }
      
      public static function getWorldMapBmd(param1:int, param2:String, param3:Boolean) : BitmapData
      {
         var _loc4_:String = "WorldMap_";
         _loc4_ += lpad(param1,4);
         _loc4_ += "_";
         _loc4_ += param2;
         _loc4_ += "_";
         _loc4_ += param3 ? "valid" : "invalid";
         return getBmdFromClassName(_loc4_);
      }
      
      public static function getWorldMapObject() : Object
      {
         var _loc1_:ByteArray = null;
         if(worldMapObj == null)
         {
            _loc1_ = ObjectAccessor.getFromObject(ImgManager.getInstance().data,[ImgType.WorldMap,"map"]) as ByteArray;
            _loc1_.uncompress();
            _loc1_.position = 0;
            worldMapObj = _loc1_.readObject();
         }
         return worldMapObj;
      }
   }
}

