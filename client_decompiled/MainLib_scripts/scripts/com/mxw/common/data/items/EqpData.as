package com.mxw.common.data.items
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.EquipItemType;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.IEquip;
   
   public dynamic class EqpData extends ItemData
   {
      
      public static const SHENQI_PARTS:Array = [EquipmentPosition.JIAN,EquipmentPosition.JING];
      
      public static const HUNJIE_PARTS:Array = [EquipmentPosition.HunJie];
      
      public static const LINGQI_PARTS:Array = [EquipmentPosition.LingQi];
      
      public static const RENJU_PARTS:Array = [EquipmentPosition.RenJu];
      
      public static const EQUIP_PARTS:Array = [EquipmentPosition.EquipA,EquipmentPosition.EquipB,EquipmentPosition.EquipC,EquipmentPosition.EquipD,EquipmentPosition.EquipE,EquipmentPosition.EquipF,EquipmentPosition.EquipG,EquipmentPosition.EquipH,EquipmentPosition.EquipI,EquipmentPosition.EquipJ,EquipmentPosition.EquipK,EquipmentPosition.EquipL,EquipmentPosition.EquipSZ,EquipmentPosition.EquipS1,EquipmentPosition.HuiZhang,EquipmentPosition.PetA,EquipmentPosition.PetB,EquipmentPosition.PetC,EquipmentPosition.PetD,EquipmentPosition.PetE,EquipmentPosition.KunChongE];
      
      public static const EQUIP_NAMES:Array = [CN.EQUIPMENT_EQUIP_A,CN.EQUIPMENT_EQUIP_B,CN.EQUIPMENT_EQUIP_C,CN.EQUIPMENT_EQUIP_D,CN.EQUIPMENT_EQUIP_E,CN.EQUIPMENT_EQUIP_F,CN.EQUIPMENT_EQUIP_G,CN.EQUIPMENT_EQUIP_H,CN.EQUIPMENT_EQUIP_I,CN.EQUIPMENT_EQUIP_J,CN.EQUIPMENT_EQUIP_K,CN.EQUIPMENT_EQUIP_L,CN.EQUIPMENT_EQUIP_SZ,CN.EQUIPMENT_EQUIP_S1,LangUtil.get("EQUIPMENT_EQUIP_HZ"),CN.PET_EQUIP_STRS[0],CN.PET_EQUIP_STRS[3],CN.PET_EQUIP_STRS[2],CN.PET_EQUIP_STRS[1],CN.PET_EQUIP_STRS[4],LangUtil.get("KUNCHONG_FENLEI"),LangUtil.get("EQUIPMENT_EQUIP_LINGQI")];
      
      public static const APTITUDE_COLORS:Array = [16777215,16777215,589593,40191,12190201,16773120,16763100];
      
      public var incSPEED:int;
      
      public var locked:int;
      
      public var incJUMP:int;
      
      public var incMMP:int;
      
      public var baseAttrValue:int;
      
      public var maxEndure:int;
      
      public var isidentify:int;
      
      public var incINT:int;
      
      public var help:String;
      
      public var incLUK:int;
      
      public var incMagicAvoid:int;
      
      public var equipTypeStr:String;
      
      public var _equip:CocoEquip;
      
      public var starLevel:int;
      
      public var incWeaponDefence:int;
      
      public var carve_id:int;
      
      public var incDEX:int;
      
      public var inlayLevel:int;
      
      public var nextId:int;
      
      public var incSTR:int;
      
      public var carve_type:int;
      
      public var incMHP:int;
      
      public var forgeAdditiveRatio:int = 0;
      
      public var level:int;
      
      public var equipType:int;
      
      public var strengthInfo:Array;
      
      public var taleAttrType:int = -1;
      
      public var specialAttrList:Array;
      
      public var specialLevel:int = 0;
      
      public var specialEffectType:int = 0;
      
      public var afterimageFlag:int = 0;
      
      public var incMagicAccuracy:int;
      
      public var inlayList:Array;
      
      public var inlayStoneType:String = "";
      
      public var aptitude:int;
      
      public var endure:int;
      
      public var strengthValue:int;
      
      protected var wzEtc:Object;
      
      public var incWeaponAccuracy:int;
      
      public var bornAttrValue:int;
      
      public var gouyu_count:String = "";
      
      public var carve_value:int;
      
      public var requestJob:String;
      
      public var strengthLevel:int;
      
      public var baseAttrType:int;
      
      public var incPAD:int;
      
      public var equipmentPosition:int;
      
      public var stageup120Persent:int;
      
      public var reforgeTime:int = 0;
      
      public var mythForgeType:int = 0;
      
      public var mythForgeCount:int = 0;
      
      public var mythWuxing:int = 0;
      
      public var mythSkillId:int = 0;
      
      public var mythSkillLevel:int = 0;
      
      public var mythWuxingLevel:int = 0;
      
      public var mythAttrList:Array;
      
      public var mythPrefixName:String = "";
      
      public var mythStarText:String = "";
      
      public var mythForgeHistory:Array;
      
      public var incMagicDefence:int;
      
      public var plusAttrList:Array;
      
      public var taleAttrValue:int = 0;
      
      public var incWeaponAvoid:int;
      
      public var stage:int;
      
      public function EqpData(param1:int)
      {
         super(param1);
      }
      
      public static function getEquipTypeDesc(param1:String) : String
      {
         switch(param1)
         {
            case "Accessory":
               return CN.EQUIPMENT_ACCESSORY;
            case "Cap":
               return CN.EQUIPMENT_CAP;
            case "Cape":
               return CN.EQUIPMENT_CAPE;
            case "Coat":
               return CN.EQUIPMENT_COAT;
            case "Face":
               return CN.EQUIPMENT_FACE;
            case "Glove":
               return CN.EQUIPMENT_GLOVE;
            case "Hair":
               return CN.EQUIPMENT_HAIR;
            case "Longcoat":
               return CN.EQUIPMENT_LONGCOAT;
            case "Pants":
               return CN.EQUIPMENT_PANTS;
            case "PetEquip":
               return CN.EQUIPMENT_PETEQUIP;
            case "Ring":
               return CN.EQUIPMENT_RING;
            case "Shield":
               return CN.EQUIPMENT_SHIELD;
            case "Shoes":
               return CN.EQUIPMENT_SHOES;
            case "Taming":
               return CN.EQUIPMENT_TAMING;
            case "Weapon":
               return CN.EQUIPMENT_WEAPON;
            default:
               return CN.EQUIPMENT_ASSORT_UNTANNED;
         }
      }
      
      protected function getAttiDesc() : String
      {
         var _loc1_:String = CN.replaceString(CN.EQUIPMENT_ASSORT,getEquipTypeDesc(this.equipTypeStr));
         if(this.incSTR > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INCSTR,this.incSTR);
         }
         if(this.incDEX > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INCDEX,this.incDEX);
         }
         if(this.incLUK > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INCLUK,this.incLUK);
         }
         if(this.incINT > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INCINT,this.incINT);
         }
         if(this.incMHP > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INCMHP,this.incMHP);
         }
         if(this.incMMP > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INCMMP,this.incMMP);
         }
         if(this.incPAD > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INCPAD,this.incPAD);
         }
         if(this.incWeaponDefence > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INC_WEAPON_DEFENCE,this.incWeaponDefence);
         }
         if(this.incMagicDefence > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INC_MAGIC_DEFENCE,this.incMagicDefence);
         }
         if(this.incWeaponAccuracy > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INC_WEAPON_ACCURACY,this.incWeaponAccuracy);
         }
         if(this.incMagicAccuracy > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INC_MAGIC_ACCURACY,this.incMagicAccuracy);
         }
         if(this.incWeaponAvoid > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INC_WEAPON_AVOID,this.incWeaponAvoid);
         }
         if(this.incMagicAvoid > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_INC_MAGIC_AVOID,this.incMagicAvoid);
         }
         if(this.incSPEED > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_SPEED,this.incSPEED);
         }
         if(this.incJUMP > 0)
         {
            _loc1_ = _loc1_.concat(CN.EQUIPMENT_JUMP,this.incJUMP);
         }
         return _loc1_.concat("</font>");
      }
      
      public function updateChangeData(param1:CocoEquip) : void
      {
         if(param1)
         {
            this._equip = param1;
            this.aptitude = param1.aptitude;
            this.endure = param1.endure;
            this.maxEndure = param1.maxEndure;
            this.baseAttrType = param1.baseAttrType;
            this.baseAttrValue = param1.baseAttrValue;
            this.bornAttrValue = param1.bornAttrValue;
            this.strengthValue = param1.strengthValue;
            this.plusAttrList = param1.plusAttrList;
            this.specialAttrList = param1.specialAttrList;
            this.inlayList = param1.inlayList;
            this.strengthLevel = param1.strengthLevel;
            this.strengthInfo = param1.strengthInfo;
            this.carve_id = param1.carve_id;
            this.carve_type = param1.carve_type;
            this.carve_value = param1.carve_value;
            this.forgeAdditiveRatio = param1.forgeAdditiveRatio;
            this.taleAttrType = param1.taleAttrType;
            this.taleAttrValue = param1.taleAttrValue;
            this.specialLevel = param1.specialLevel;
            this.specialEffectType = param1.specialEffectType;
            this.afterimageFlag = param1.afterimageFlag;
            this.stageup120Persent = param1.stageup120Persent;
            this.reforgeTime = param1.reforgeTime;
            this.mythForgeType = param1.mythForgeType;
            this.mythForgeCount = param1.mythForgeCount;
            this.mythWuxing = param1.mythWuxing;
            this.mythSkillId = param1.mythSkillId;
            this.mythSkillLevel = param1.mythSkillLevel;
            this.mythWuxingLevel = param1.mythWuxingLevel;
            this.mythAttrList = param1.mythAttrList;
            this.setBaseInfo();
         }
      }
      
      protected function setRequires() : void
      {
         this.incPAD = ObjectAccessor.getFromObject(wzItem,["info","incPAD"]);
         this.incSTR = ObjectAccessor.getFromObject(wzItem,["info","incSTR"]);
         this.incDEX = ObjectAccessor.getFromObject(wzItem,["info","incDEX"]);
         this.incINT = ObjectAccessor.getFromObject(wzItem,["info","incINT"]);
         this.incLUK = ObjectAccessor.getFromObject(wzItem,["info","incLUK"]);
         this.incMHP = ObjectAccessor.getFromObject(wzItem,["info","incMHP"]);
         this.incMMP = ObjectAccessor.getFromObject(wzItem,["info","incMMP"]);
      }
      
      override protected function initVars() : void
      {
         if(wzItem)
         {
            this.stage = int(wzItem.stage);
            this.nextId = int(wzItem.next);
            reqLevel = int(wzItem.reqLevel);
            reqJob = int(wzItem.reqJob);
         }
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         this.wzEtc = ObjectAccessor.getFromObject(_loc1_,["basic",this.equipTypeStr]);
         if(this.wzEtc)
         {
            this.baseAttrType = ItemFactory.SUB_ATTR_TYPES[ItemFactory.SUB_ATTR_TYPE_EN_NAMES.indexOf(this.wzEtc.type)];
            if(this.wzEtc["stage" + this.stage])
            {
               this.endure = this.maxEndure = int(this.wzEtc["stage" + this.stage].endure);
               this.baseAttrValue = int(this.wzEtc["stage" + this.stage].attribute);
            }
         }
         desc = getDesc();
         this.setBaseInfo();
      }
      
      private function setBaseInfo() : void
      {
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc1_:int = EquipmentPosition.getItemEquipPosition(id);
         var _loc2_:String = LangUtil.get("EQPDATA_ZHUANGBEI_FENLEI") + "　" + EQUIP_NAMES[EQUIP_PARTS.indexOf(_loc1_)];
         var _loc3_:String = "<br/>" + LangUtil.get("EQPDATA_ZHUANGBEI_JIESHU") + "　" + this.stage + CN.SHOULIJIAN_PANEL_JIE;
         var _loc4_:* = "<br/>" + LangUtil.get("MTOOTIP_REPLEVEL") + reqLevel + CN.QUEST_ITEMHAND_PETCELL;
         if(ItemType.isItemAPlayerZhuangBei(id))
         {
            _loc5_ = int(API.dataCenter.stats.level);
            this.requestJob = this.getJobDescById(reqJob);
         }
         else
         {
            _loc5_ = int(API.dataCenter.getPetMaxLevel());
            this.requestJob = "<br/>";
         }
         if(reqLevel > _loc5_)
         {
            _loc4_ = "<font color=\"#ff0000\">" + _loc4_ + "</font>";
         }
         baseInfo = _loc2_ + _loc3_ + _loc4_ + "<br/>" + this.requestJob;
         if(ItemFactory.isItemAYuLian(id))
         {
            _loc6_ = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
            _loc7_ = ObjectAccessor.getFromObject(_loc6_,["special","inlay","stage" + this.stage,"count"]);
            this.gouyu_count = LangUtil.get("EQPDATA_ZHUANGBEI_XIANGQIAN_GOUYUSHU") + " 【" + _loc7_ + "】";
         }
      }
      
      protected function setEqpCategory() : void
      {
         this.equipType = EquipItemType.getTypeFromId(id);
         this.equipTypeStr = EquipItemType.getTypeNameFromId(id);
      }
      
      public function convertFromIEquip(param1:IEquip) : void
      {
      }
      
      public function getSubArrValue(param1:int) : int
      {
         return this._equip ? this._equip.getSubArrValue(param1) : 0;
      }
      
      protected function getJobDescById(param1:int) : String
      {
         var _loc2_:String = CN.ITEM_FIT_JOB;
         if(param1 != 0)
         {
            _loc2_ += JobTool.getJobName(param1);
         }
         else
         {
            _loc2_ += CN.ITEM_ANY_JOB_OK;
         }
         if(isFitMe(ItemData.FIT_JOB))
         {
            return _loc2_;
         }
         return "<font color=\'#ff0000\'>" + _loc2_ + "</font>";
      }
      
      override protected function initObjects() : void
      {
         super.initObjects();
         wzItem = ObjectAccessor.getFromObject(wzBigObject,["info"]);
         this.initVars();
         this.setEqpCategory();
         this.setRequires();
      }
      
      protected function getGenderDesc() : String
      {
         return "";
      }
   }
}

