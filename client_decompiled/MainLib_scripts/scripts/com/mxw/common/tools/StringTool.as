package com.mxw.common.tools
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.ImgManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import flash.geom.Point;
   
   public class StringTool
   {
      
      public function StringTool()
      {
         super();
      }
      
      public static function getNpcLocation(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"NpcLocation");
         return ObjectAccessor.getFromObject(_loc2_,[ImgUtil.lpad(param1,8),"0"]);
      }
      
      public static function getPlusPositionConfig(param1:int, param2:String) : Object
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc3_,["plus","stage" + param1,param2]);
      }
      
      public static function getWZData() : Array
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc1_:Array = [];
         _loc2_ = ImgUtil.getImg(ImgType.Etc,"ForbiddenName");
         for(_loc4_ in _loc2_)
         {
            _loc3_ = ObjectAccessor.getFromObject(_loc2_,_loc4_);
            _loc1_.push(_loc3_);
         }
         return _loc1_;
      }
      
      public static function getChengJiuObj(param1:int, param2:int) : Object
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.ChengJiu,"Tab" + param1);
         return ObjectAccessor.getFromObject(_loc3_,"node" + param2);
      }
      
      public static function checkNameForbidden(param1:String) : Boolean
      {
         var _loc4_:RegExp = null;
         var _loc2_:Array = getWZData();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = new RegExp(_loc2_[_loc3_],"g");
            if(param1.match(_loc4_).length > 0)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public static function getAllMapIds() : Array
      {
         var _loc4_:String = null;
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc1_:Array = [];
         var _loc2_:Array = [ImgType.Map0,ImgType.Map1,ImgType.Map2,ImgType.Map3,ImgType.Map4,ImgType.Map5,ImgType.Map6,ImgType.Map7,ImgType.Map8,ImgType.Map9];
         var _loc3_:ImgManager = ImgManager.getInstance();
         for each(_loc4_ in _loc2_)
         {
            if(_loc3_.data.hasOwnProperty(_loc4_))
            {
               _loc5_ = ObjectAccessor.getFromObject(_loc3_.data,_loc4_);
               for(_loc6_ in _loc5_)
               {
                  _loc1_.push(parseInt(_loc6_));
               }
            }
         }
         return _loc1_;
      }
      
      public static function getAllCardObjLevel() : Object
      {
         var _loc3_:* = undefined;
         var _loc1_:Array = new Array();
         var _loc2_:Object = ImgManager.getInstance().data[ImgType.Card];
         for(_loc3_ in _loc2_)
         {
            _loc1_.push(_loc3_);
         }
         _loc1_.sort();
         return _loc1_;
      }
      
      public static function get_FuZhuWuPin_id_KZF() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"BeibaoKuozhan");
         return ObjectAccessor.getFromObject(_loc1_,"itemid");
      }
      
      public static function getShenQiAuraEffectName(param1:int) : String
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.ShenQi,param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","aura"]) as String;
      }
      
      public static function getSkillString(param1:int, param2:String = "name") : String
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.String_,"Skill");
         var _loc4_:String = ImgUtil.getSkillNumName(param1);
         return ObjectAccessor.getFromObject(_loc3_,[_loc4_,param2]);
      }
      
      public static function getMapTipString(param1:int, param2:int, param3:String = "Title") : String
      {
         var _loc4_:String = null;
         var _loc5_:Object = null;
         var _loc6_:Object = ImgUtil.getImg(ImgType.String_,"ToolTipHelp");
         _loc5_ = ObjectAccessor.getFromObject(_loc6_,["Mapobject",param1,param2]);
         return _loc5_[param3];
      }
      
      public static function getStageUpEquipConfig(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc2_,["stageup","stage" + param1]);
      }
      
      public static function getFuBenObj(param1:int) : Object
      {
         var _loc2_:String = null;
         _loc2_ = param1 > 10000 ? "FuBen_Hide" : "FuBen";
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,_loc2_);
         return ObjectAccessor.getFromObject(_loc3_,["" + param1]);
      }
      
      public static function getNPCListFromMapid(param1:int) : Array
      {
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc2_:Object = PicTool.getMapObject(param1);
         if(_loc2_)
         {
            _loc3_ = ObjectAccessor.getFromObject(_loc2_,"life");
            if(_loc3_)
            {
               _loc4_ = [];
               for each(_loc5_ in _loc3_)
               {
                  if(_loc5_.type == "n")
                  {
                     _loc6_ = {};
                     _loc7_ = int(_loc5_.id);
                     _loc6_.id = _loc7_;
                     _loc6_.name = StringTool.getNpcString(_loc7_,"name");
                     _loc6_.func = StringTool.getNpcString(_loc7_,"func") || "";
                     _loc6_.x = _loc5_.x;
                     _loc6_.y = _loc5_.y;
                     _loc4_.push(_loc6_);
                  }
               }
               _loc4_.sortOn("func",Array.DESCENDING);
               return _loc4_.length > 0 ? _loc4_ : null;
            }
            return null;
         }
         return null;
      }
      
      public static function IsMapAMainMap(param1:int) : Object
      {
         var _loc5_:Object = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"WorldMap");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,"front");
         var _loc4_:int = 0;
         while(_loc4_ < 1000)
         {
            _loc5_ = ObjectAccessor.getFromObject(_loc3_,_loc4_ + "");
            if(!_loc5_)
            {
               break;
            }
            if(lpad(_loc5_.mapid,8) == lpad(param1,8))
            {
               return _loc5_;
            }
            _loc4_++;
         }
         return null;
      }
      
      public static function get_FuZhuWuPin_id_cangku_KZF() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"CangKuKuoZhan");
         return ObjectAccessor.getFromObject(_loc1_,"itemid");
      }
      
      public static function get_FuZhuWuPin_id_cangku_KZF_count(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"CangKuKuoZhan");
         var _loc3_:Array = ObjectAccessor.getFromObject(_loc2_,"itemCnt").split(";");
         return int(_loc3_[param1]);
      }
      
      public static function isPreviewFufeiType(param1:int) : Boolean
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.LiBao,"" + param1);
         return ObjectAccessor.getFromObject(_loc2_,["spec","type"]) == "libao_fufei" ? true : false;
      }
      
      public static function getOneMobPostion(param1:int, param2:int) : Point
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc3_:Object = PicTool.getMapObject(param1);
         if(_loc3_)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc3_,"life");
            if(_loc4_)
            {
               for each(_loc5_ in _loc4_)
               {
                  if(_loc5_.type == "m")
                  {
                     _loc6_ = int(parseInt(_loc5_.id));
                     if(_loc6_ == param2)
                     {
                        return new Point(_loc5_.x,_loc5_.y);
                     }
                  }
               }
            }
         }
         return null;
      }
      
      public static function getReviveInfo() : Object
      {
         return ImgUtil.getImg(ImgType.Etc,"revive");
      }
      
      public static function getResetStrengthLevelConfig(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc2_,["resetStrength","stage" + param1]);
      }
      
      public static function getPortalsFromMapid(param1:int) : Array
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc2_:Object = PicTool.getMapObject(param1);
         var _loc3_:Array = [];
         if(_loc2_)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc2_,"portal");
            if(_loc4_)
            {
               while(_loc5_ < int.MAX_VALUE)
               {
                  _loc6_ = ObjectAccessor.getFromObject(_loc4_,_loc5_ + "");
                  if(!_loc6_)
                  {
                     break;
                  }
                  if(ObjectAccessor.getFromObject(_loc6_,"pt") == 2 || ObjectAccessor.getFromObject(_loc6_,"pt") == 7)
                  {
                     _loc3_.push({
                        "name":LangUtil.get("CHUAN_SONG_DIAN"),
                        "func":StringTool.getMapString(ObjectAccessor.getFromObject(_loc6_,"tm")) || "",
                        "x":_loc6_.x,
                        "y":_loc6_.y
                     });
                  }
                  _loc5_++;
               }
               return _loc3_.length > 0 ? _loc3_ : null;
            }
         }
         return null;
      }
      
      public static function getCarveValueConfig(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc2_,["carve","value","" + param1]);
      }
      
      public static function getPetSkillString(param1:int, param2:String = "name") : String
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.String_,"PetSkill");
         return ObjectAccessor.getFromObject(_loc3_,[param1,param2]);
      }
      
      public static function getBaoXiangItemIdFromType(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Box,"baoxiang");
         return ObjectAccessor.getFromObject(_loc2_,[param1 + "","itemid"]);
      }
      
      public static function getCardObjFromLevelItem(param1:int, param2:int) : Object
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.Card,param1 + "");
         return ObjectAccessor.getFromObject(_loc3_,param2 + "");
      }
      
      public static function getHuiZhangStageUpconfig(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc2_,["huiZhangStageUp",param1]);
      }
      
      public static function getXiuXingInfoObject(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.XiuXing,"info");
         return ObjectAccessor.getFromObject(_loc2_,["cooldown","" + param1]);
      }
      
      public static function getChengJiuTotalObj() : Array
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:Object = null;
         var _loc1_:Array = new Array();
         var _loc2_:ImgManager = ImgManager.getInstance();
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_.data,ImgType.ChengJiu);
         var _loc4_:int = 1;
         while(_loc4_ < 100)
         {
            if(!_loc3_.hasOwnProperty("Tab" + _loc4_))
            {
               break;
            }
            _loc5_ = ImgUtil.getImg(ImgType.ChengJiu,"Tab" + _loc4_);
            _loc6_ = new Object();
            _loc1_.push(_loc6_);
            _loc6_.name = ObjectAccessor.getFromObject(_loc5_,"name");
            _loc6_.nodes = new Array();
            _loc7_ = 1;
            while(_loc7_ < 1000)
            {
               _loc8_ = ObjectAccessor.getFromObject(_loc5_,"node" + _loc7_);
               if(!_loc8_)
               {
                  break;
               }
               _loc6_.nodes.push(_loc8_);
               _loc7_++;
            }
            _loc4_++;
         }
         return _loc1_;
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
      
      public static function getFuDaiItemIdFromType(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Box,"fudai");
         return ObjectAccessor.getFromObject(_loc2_,[param1 + "","itemid"]);
      }
      
      public static function getNpcString(param1:int, param2:String = "name") : String
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.String_,"Npc");
         return ObjectAccessor.getFromObject(_loc3_,[ImgUtil.getNpcNumName(param1),param2]);
      }
      
      public static function getXiuXingProblemObject(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.XiuXing,"problems");
         return ObjectAccessor.getFromObject(_loc2_,"" + param1);
      }
      
      public static function getNoPathFindMaps() : Array
      {
         var _loc3_:int = 0;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Pvp,"open");
         var _loc2_:Array = new Array();
         for each(_loc3_ in _loc1_.rawAttributeMaps)
         {
            _loc2_.push(_loc3_);
         }
         return _loc2_;
      }
      
      public static function isPreviewLibaoType(param1:int) : Boolean
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.LiBao,"" + param1);
         return ObjectAccessor.getFromObject(_loc2_,["spec","type"]) == "libao" ? true : false;
      }
      
      public static function getPveData() : Object
      {
         var _loc1_:Object = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pve,"level");
         var _loc3_:Object = ImgUtil.getImg(ImgType.Pve,"common");
         return {
            "common":_loc3_,
            "level":_loc2_
         };
      }
      
      public static function isMonsterAMouse(param1:int) : Boolean
      {
         var _loc2_:String = lpad(param1,7);
         if(_loc2_.substr(0,2) == "41")
         {
            return true;
         }
         return false;
      }
      
      public static function getAllFuBenObj() : Array
      {
         var _loc4_:Object = null;
         var _loc1_:Array = new Array();
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"FuBen");
         var _loc3_:int = 0;
         while(_loc3_ < 10000)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc2_,["" + _loc3_]);
            if(_loc4_ == null)
            {
               break;
            }
            _loc1_.push(_loc4_);
            _loc3_++;
         }
         return _loc1_;
      }
      
      public static function getJobDesc(param1:int) : String
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"job");
         return ObjectAccessor.getFromObject(_loc2_,[param1 + "","desc"]);
      }
      
      public static function getNPCPosition(param1:int, param2:int) : Point
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc3_:Object = PicTool.getMapObject(param1);
         if(_loc3_)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc3_,"life");
            if(_loc4_)
            {
               for each(_loc5_ in _loc4_)
               {
                  if(_loc5_.type == "n")
                  {
                     _loc6_ = int(parseInt(_loc5_.id));
                     if(_loc6_ == param2)
                     {
                        return new Point(_loc5_.x,_loc5_.y);
                     }
                  }
               }
            }
         }
         return null;
      }
      
      public static function getBaoShiMergeZhenqi(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc2_,["merge","level" + param1,"needMoney"]);
      }
      
      public static function getCZHuodongObj() : Object
      {
         return ImgUtil.getImg(ImgType.CzHuodong,"data");
      }
      
      public static function getYiZhiString(param1:int, param2:String = "name") : String
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.String_,"Spirit");
         return ObjectAccessor.getFromObject(_loc3_,[param1 + "",param2]);
      }
      
      public static function getPetType(param1:int) : int
      {
         return param1 / 100;
      }
      
      public static function getEtcXiuliPrice(param1:int) : Array
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc3_:Array = [];
         _loc3_.push(ObjectAccessor.getFromObject(_loc2_,["naijiu","repair","stage" + param1,"normalPrice"]));
         _loc3_.push(ObjectAccessor.getFromObject(_loc2_,["naijiu","repair","stage" + param1,"specialPrice"]));
         return _loc3_;
      }
      
      public static function getXielunyanFromType(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"XieLunYan");
         return ObjectAccessor.getFromObject(_loc2_,["stage" + param1]);
      }
      
      public static function getMengHuanLingZhuId() : int
      {
         return 15040001;
      }
      
      public static function getBaoShiMergeRatio(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc2_,["merge","level" + param1,"prob"]);
      }
      
      public static function replaceForbiddenName(param1:String, param2:Array = null) : String
      {
         var _loc5_:int = 0;
         var _loc6_:String = null;
         var _loc7_:RegExp = null;
         var _loc3_:Array = getWZData();
         if(param2)
         {
            _loc5_ = 0;
            while(_loc5_ < param2.length)
            {
               _loc6_ = param2[_loc5_].name;
               if(param1.indexOf(_loc6_) != -1)
               {
                  param1 = param1.replace(new RegExp(_loc6_,"g"),"%%%" + _loc5_ + "%%%");
               }
               _loc5_++;
            }
         }
         _loc5_ = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc7_ = new RegExp(_loc3_[_loc5_],"g");
            param1 = param1.replace(_loc7_,"*");
            _loc5_++;
         }
         if(param2)
         {
            _loc5_ = 0;
            while(_loc5_ < param2.length)
            {
               _loc6_ = param2[_loc5_].name;
               if(param1.indexOf("%%%" + _loc5_ + "%%%") != -1)
               {
                  param1 = param1.replace(new RegExp("%%%" + _loc5_ + "%%%","g"),_loc6_);
               }
               _loc5_++;
            }
         }
         var _loc4_:RegExp = /\*{4,}/g;
         return param1.replace(_loc4_,"***");
      }
      
      public static function getMengHuanFuId() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc1_,["plus","fullone","needItemId"]);
      }
      
      public static function getEliteCopyData() : Array
      {
         var _loc3_:Object = null;
         var _loc1_:Array = [];
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"Hero");
         for each(_loc3_ in _loc2_)
         {
            _loc1_.push(_loc3_);
         }
         return _loc1_;
      }
      
      public static function getSkillBookString(param1:int, param2:String = "bookName") : String
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.String_,"Skill");
         var _loc4_:String = ImgUtil.getSkillBookNumNameFromJobId(param1);
         return ObjectAccessor.getFromObject(_loc3_,[_loc4_,param2]);
      }
      
      public static function getMapString(param1:int, param2:String = "mapName") : String
      {
         if(param1 == 100030001 && param2 == "mapName")
         {
            return "火影世界";
         }
         var _loc4_:Object = null;
         var _loc6_:* = undefined;
         var _loc3_:String = CN.replaceString(LangUtil.get("STRINGTOOL_LACK_MAPNAME"),param1);
         var _loc5_:Object = ImgUtil.getImg(ImgType.String_,"Map");
         for(_loc6_ in _loc5_)
         {
            if(parseInt(_loc6_) == param1)
            {
               _loc4_ = _loc5_[_loc6_];
               break;
            }
         }
         if(_loc4_)
         {
            _loc3_ = _loc4_[param2];
         }
         return _loc3_;
      }
      
      public static function getTeShuWuPinType(param1:int) : String
      {
         var _loc2_:String = "";
         var _loc3_:Object = ImgUtil.getImg(ImgType.TeShuWuPin,param1);
         return ObjectAccessor.getFromObject(_loc3_,["spec","type"]);
      }
      
      public static function getItemStringObject(param1:int) : Object
      {
         var _loc2_:String = ItemType.getItemStringImgTypeFromId(param1);
         var _loc3_:Object = ImgUtil.getImg(ImgType.String_,_loc2_);
         var _loc4_:Object = ObjectAccessor.getFromObject(_loc3_,param1 + "");
         if(_loc4_ != null && (param1 == 15023001 || param1 == 15023002 || param1 == 15023003 || param1 == 15023004))
         {
            var _loc5_:String = String(_loc4_.desc);
            if(param1 == 15023001)
            {
               _loc5_ = _loc5_.split("+100").join("+1000");
            }
            else if(param1 == 15023002)
            {
               _loc5_ = _loc5_.split("+50").join("+500");
            }
            else if(param1 == 15023003)
            {
               _loc5_ = _loc5_.split("+10").join("+100");
            }
            else if(param1 == 15023004)
            {
               _loc5_ = _loc5_.split("+20").join("+200");
            }
            _loc4_.desc = _loc5_;
         }
         return _loc4_;
      }
      
      public static function getRenJuStringObject(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.String_,"RenJu");
         return ObjectAccessor.getFromObject(_loc2_,param1 + "");
      }
      
      public static function getPetString(param1:int, param2:String = "name") : String
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.Pet,param1);
         return ObjectAccessor.getFromObject(_loc3_,["info",param2]);
      }
      
      public static function getStrengthEquipConfig(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc2_,["strength","level" + param1]);
      }
      
      public static function getItemTypeById(param1:int) : String
      {
         return EquipItemType.getTypeNameFromId(param1);
      }
      
      public static function getNpcNameWidthMapName(param1:int) : String
      {
         var _loc2_:String = getNpcString(param1);
         var _loc3_:int = int(StringTool.getNpcLocation(param1));
         var _loc4_:String = StringTool.getMapString(_loc3_);
         return "[" + _loc4_ + "]" + _loc2_;
      }
      
      public static function get_FuZhuWuPin_id_beibao_KZF_count(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"BeibaoKuozhan");
         var _loc3_:Array = ObjectAccessor.getFromObject(_loc2_,"itemCnt").split(";");
         return int(_loc3_[param1]);
      }
      
      public static function getTutorShopData() : Array
      {
         var _loc3_:String = null;
         var _loc1_:Array = [];
         var _loc2_:Object = ImgUtil.getImg(ImgType.Tutor,"shop");
         for(_loc3_ in _loc2_)
         {
            _loc1_.push({
               "id":_loc3_,
               "exp":_loc2_[_loc3_].exp,
               "fame":_loc2_[_loc3_].fame,
               "name":_loc2_[_loc3_].name,
               "desc":_loc2_[_loc3_].desc
            });
         }
         return _loc1_;
      }
      
      public static function isFuDaiLeiItemByID(param1:int) : Boolean
      {
         var _loc3_:Object = null;
         if(param1 == 15008005)
         {
            return false;
         }
         var _loc2_:Object = ImgUtil.getImg(ImgType.Box,"fudai");
         if(!_loc2_)
         {
            return false;
         }
         for each(_loc3_ in _loc2_)
         {
            if(_loc3_["itemid"] == param1)
            {
               return true;
            }
         }
         return false;
      }
      
      public static function getStringSkillData(param1:int) : String
      {
         var _loc2_:String = "";
         var _loc3_:Object = ImgUtil.getImg(ImgType.String_,"Skill");
         _loc3_ = ObjectAccessor.getFromObject(_loc3_,lpad(param1,7));
         var _loc4_:Object = ObjectAccessor.getFromObject(_loc3_,["desc"]);
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc3_,["name"]);
         return _loc2_ + ("【" + _loc5_ + "】<br/>" + _loc4_);
      }
      
      public static function isPreviewLibao(param1:int) : Boolean
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.LiBao,"" + param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","preview"]) == 1 ? true : false;
      }
      
      public static function getmapmoveInfo() : Object
      {
         return ImgUtil.getImg(ImgType.Etc,"mapmove");
      }
      
      public static function isPreviewLibaoTypeWuxing(param1:int) : Boolean
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.TeShuWuPin,"" + param1);
         return ObjectAccessor.getFromObject(_loc2_,["spec","type"]) == "jineng" ? true : false;
      }
      
      public static function getRenwuJuanzhouMapId(param1:int) : int
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.TeShuWuPin,param1);
         return ObjectAccessor.getFromObject(_loc2_,["spec","params","map"]);
      }
      
      public static function getCardObjFromLevel(param1:int) : Object
      {
         return ImgUtil.getImg(ImgType.Card,param1 + "");
      }
      
      public static function getPveLevelData(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pve,"level");
         return ObjectAccessor.getFromObject(_loc2_,["" + param1]);
      }
      
      public static function getStrengthLibaoConfig(param1:int) : Object
      {
         return ImgUtil.getImg(ImgType.LiBao,"" + param1);
      }
      
      public static function getReqLevelFromMapId(param1:int) : int
      {
         var _loc2_:Object = PicTool.getMapObject(param1);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","reqLevel"]);
         return _loc3_ || 0;
      }
      
      public static function get_FuZhuWuPin_id_BGF() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"biguan");
         return ObjectAccessor.getFromObject(_loc1_,"itemid");
      }
      
      public static function getItemString(param1:int, param2:String = "name") : String
      {
         var _loc3_:Object = getItemStringObject(param1);
         return ObjectAccessor.getFromObject(_loc3_,[param2]);
      }
      
      public static function getMobString(param1:int, param2:String = "name") : String
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.String_,"Mob");
         var _loc4_:String = ObjectAccessor.getFromObject(_loc3_,[param1,param2]);
         if(_loc4_ != null)
         {
            return _loc4_;
         }
         return "Mob_" + param1 + " 缺少名字";
      }
      
      public static function getResetEquipPropConfig() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc1_,["changeAptitude"]);
      }
      
      public static function getJobChar(param1:int, param2:int) : int
      {
         var _loc4_:String = null;
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,"job");
         if(param2 == 1)
         {
            _loc4_ = "charmale";
         }
         else
         {
            _loc4_ = "charfemale";
         }
         return ObjectAccessor.getFromObject(_loc3_,["" + param1,_loc4_]);
      }
   }
}

