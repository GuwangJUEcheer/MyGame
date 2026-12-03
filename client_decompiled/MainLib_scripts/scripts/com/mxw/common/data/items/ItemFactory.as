package com.mxw.common.data.items
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.EquipItemType;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.attribute.SubAttrType;
   import com.mxw.data.cashshop.CashItemInfo;
   import com.mxw.data.cashshop.ShoppingCarItemInfo;
   import com.mxw.data.cashshop.TradedCashItemInfo;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CoupleRing;
   import com.mxw.data.item.IEquip;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.item.LingQi;
   import com.mxw.data.item.RenJu;
   import com.mxw.data.item.ShenQi;
   
   public class ItemFactory
   {
      
      private static var obj:Object;
      
      public static const SUB_ATTR_TYPES:Array = [SubAttrType.MONEY,SubAttrType.MAXHP,SubAttrType.MAXMP,SubAttrType.MAXTP,SubAttrType.ATK,SubAttrType.DEF,SubAttrType.BSK,SubAttrType.AVD,SubAttrType.ATK_SPEED,SubAttrType.WLK_SPEED,SubAttrType.SKILL_LEVEL,SubAttrType.ATK_RATE,SubAttrType.DAMAGE_REFLECT,SubAttrType.DAMAGE_REDUCE,SubAttrType.IGNORE_DEF,SubAttrType.ANQI_TRIGGER,SubAttrType.MOB_EXP];
      
      public static const SUB_ATTR_TYPE_EN_NAMES:Array = ["money","maxhp","maxmp","maxtp","atk","def","bsk","avd","atkspeed","wlkspeed","skill_level","atk_tate","damage_reflect","damage_reduce","ignore_def","anqi_trigger","mob_exp"];
      
      public static var SUB_ATTR_TYPE_NAMES:Array = ["",CN.ITEM_ATTR_NAME_MAXHP,CN.ITEM_ATTR_NAME_MAXMP,CN.ITEM_ATTR_NAME_MAXTP,CN.ITEM_ATTR_NAME_ATK,CN.ITEM_ATTR_NAME_DEF,CN.ITEM_ATTR_NAME_BSK,CN.ITEM_ATTR_NAME_AVD,CN.ITEM_ATTR_NAME_ATK_SPEED,CN.ITEM_ATTR_NAME_WLK_SPEED,LangUtil.get("ITEMFACTORY_SKILL_LEVEL"),LangUtil.get("ITEMFACTORY_ATK_TATE"),LangUtil.get("ITEMFACTORY_DAMAGE_REFLECT"),LangUtil.get("ITEMFACTORY_DAMAGE_REDUCE"),LangUtil.get("ITEMFACTORY_IGNORE_DEF"),LangUtil.get("ITEMFACTORY_ANQI_TRIGGER"),LangUtil.get("ITEMFACTORY_MOB_EXP")];
      
      public static const SERIES_EQUIP_DAT_NAMES:Array = ["dengjie","quanzi","manxin","manrong"];
      
      public static const ZB_LINGHUA_TRUE_COLORS:Array = [16763100,16763101,16763356,16763357,16763358];
      
      public static const ZB_LINGHUA_TRUE_ALPHAS:Array = [1,1,1,1,1];
      
      public static const ZB_LINGHUA_TRUE_RATIOS:Array = [0,70,145,210,255];
      
      private static const ZB_LINGHUA_NAME_COLORS:Array = ["#ffd86b","#ffbf63","#ff9bb2","#d988ff","#ae6dff"];
      
      private static const TOTAL_EQUIP_COUNT:int = 12;
      
      public function ItemFactory()
      {
         super();
      }
      
      public static function getHPItems() : Array
      {
         var _loc1_:ConsumeData = null;
         var _loc3_:IItem = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in API.dataCenter.commonItems)
         {
            if(ItemType.isItemXiaoHaoHp(_loc3_.itemId))
            {
               _loc1_ = IItem2ItemData(_loc3_) as ConsumeData;
               if(_loc1_.isFitMe())
               {
                  _loc2_.push(_loc1_);
               }
            }
         }
         return _loc2_;
      }
      
      public static function isItemAHuiZhang(param1:int) : Boolean
      {
         var _loc2_:int = EquipmentPosition.getItemEquipPosition(param1);
         if(_loc2_ == EquipmentPosition.HuiZhang)
         {
            return true;
         }
         return false;
      }
      
      public static function createInitHunjietems(param1:ItemList) : Array
      {
         var _loc3_:IItem = null;
         var _loc4_:HunjieData = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in param1)
         {
            _loc4_ = new HunjieData(_loc3_.itemId);
            _loc4_.position = _loc3_.position;
            _loc4_.expiration = _loc3_.expiration;
            _loc4_.canTrade = _loc3_.canTrade == 1;
            _loc4_.updateChangeData(_loc3_ as CoupleRing);
            _loc2_.push(_loc4_);
         }
         return _loc2_;
      }
      
      public static function getEqpItemData(param1:CocoEquip) : EqpData
      {
         var _loc2_:EqpData = null;
         _loc2_ = new EqpData(param1.itemId);
         _loc2_.moneyType = param1.moneyType;
         _loc2_.position = param1.position;
         _loc2_.expiration = param1.expiration;
         _loc2_.canTrade = param1.canTrade == 1;
         _loc2_.crashTime = param1.crashTime;
         _loc2_.putOn = param1.putOn;
         _loc2_.updateChangeData(param1 as CocoEquip);
         return _loc2_;
      }
      
      public static function getItemNameHtml(param1:*) : String
      {
         var _loc2_:String = null;
         if(!param1)
         {
            return "";
         }
         _loc2_ = Boolean(param1.hasOwnProperty("name")) ? param1.name : "";
         if(!isMythRainbowItem(param1))
         {
            return _loc2_;
         }
         return buildMythRainbowNameHtml(_loc2_);
      }
      
      public static function getMythRainbowGradientHtml(param1:String) : String
      {
         return buildMythRainbowNameHtml(normalizeMythRainbowGradientSource(param1));
      }
      
      public static function getMythRainbowPlusAttrHtml(param1:String) : String
      {
         return buildMythRainbowNameHtml(param1);
      }
      
      public static function isMythForgedItem(param1:*) : Boolean
      {
         if(!param1)
         {
            return false;
         }
         if(param1 is EqpData)
         {
            return param1.mythForgeCount > 0 || param1.mythSkillId > 0 || param1.mythWuxing > 0 || Boolean(param1.mythAttrList) && param1.mythAttrList.length > 0;
         }
         if(param1 is CocoEquip)
         {
            return param1.mythForgeCount > 0 || param1.mythSkillId > 0 || param1.mythWuxing > 0 || Boolean(param1.mythAttrList) && param1.mythAttrList.length > 0;
         }
         if(param1.hasOwnProperty("mythForgeCount") || param1.hasOwnProperty("mythSkillId") || param1.hasOwnProperty("mythWuxing") || param1.hasOwnProperty("mythAttrList"))
         {
            return int(param1.mythForgeCount) > 0 || int(param1.mythSkillId) > 0 || int(param1.mythWuxing) > 0 || Boolean(param1.mythAttrList) && param1.mythAttrList.length > 0;
         }
         return false;
      }
      
      public static function isMythRainbowItem(param1:*) : Boolean
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         if(!isMythForgedItem(param1))
         {
            return false;
         }
         if(param1.hasOwnProperty("mythForgeType"))
         {
            _loc2_ = decodeMythForgeHistory(int(param1.mythForgeType));
            for each(_loc3_ in _loc2_)
            {
               if(_loc3_ >= 3)
               {
                  if((_loc2_.filter(function(param1:*, ... rest):Boolean
                  {
                     return int(param1) >= 3;
                  }) as Array).length >= 3)
                  {
                     return true;
                  }
               }
            }
         }
         return false;
      }
      
      private static function decodeMythForgeHistory(param1:int) : Array
      {
         var _loc2_:Array = [];
         while(param1 > 0 && _loc2_.length < 5)
         {
            _loc2_.unshift(param1 % 10);
            param1 /= 10;
         }
         return _loc2_;
      }
      
      private static function buildMythRainbowNameHtml(param1:String) : String
      {
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc2_:String = "";
         var _loc3_:int = 0;
         if(!param1)
         {
            return "";
         }
         while(_loc3_ < param1.length)
         {
            if(param1.substr(_loc3_,5) == "<br/>")
            {
               _loc2_ += "<br/>";
               _loc3_ += 5;
            }
            else if(param1.substr(_loc3_,4) == "<br>")
            {
               _loc2_ += "<br>";
               _loc3_ += 4;
            }
            else if(param1.charAt(_loc3_) == "\r")
            {
               _loc2_ += "\r";
               _loc3_++;
            }
            else if(param1.charAt(_loc3_) == "\n")
            {
               _loc2_ += "\n";
               _loc3_++;
            }
            else
            {
               _loc5_ = param1.charAt(_loc3_);
               _loc4_ = ZB_LINGHUA_NAME_COLORS[_loc3_ % ZB_LINGHUA_NAME_COLORS.length];
               _loc2_ += "<font color=\'" + _loc4_ + "\'>" + _loc5_ + "</font>";
               _loc3_++;
            }
         }
         return _loc2_;
      }
      
      private static function normalizeMythRainbowGradientSource(param1:String) : String
      {
         var _loc2_:String = null;
         if(!param1)
         {
            return "";
         }
         _loc2_ = param1.split("<br/>").join("[[BR]]");
         _loc2_ = _loc2_.split("<br>").join("[[BR]]");
         _loc2_ = _loc2_.replace(/<[^>]+>/g,"");
         return _loc2_.split("[[BR]]").join("<br/>");
      }
      
      public static function isFullStone(param1:Array) : Boolean
      {
         var _loc2_:EqpData = null;
         if(Boolean(param1) && param1.length == TOTAL_EQUIP_COUNT)
         {
            for each(_loc2_ in param1)
            {
               if(!getInlayState(_loc2_.inlayList))
               {
                  return false;
               }
            }
            return true;
         }
         return false;
      }
      
      public static function getCocoInventoryType(param1:int) : int
      {
         return 0;
      }
      
      public static function getBaseAttrName(param1:int) : String
      {
         return SUB_ATTR_TYPE_NAMES[SUB_ATTR_TYPES.indexOf(param1)];
      }
      
      public static function getFullStoneCount(param1:Array) : int
      {
         var _loc3_:EqpData = null;
         var _loc2_:int = 0;
         if(param1)
         {
            for each(_loc3_ in param1)
            {
               if(ItemType.isItemAPlayerZhuangBei(_loc3_.id) && getInlayState(_loc3_.inlayList) && !ItemType.isItemAShiZhuang(_loc3_.id) && !ItemFactory.isItemAYuLian(_loc3_.id) && !ItemFactory.isItemAHuiZhang(_loc3_.id))
               {
                  _loc2_++;
               }
            }
            return _loc2_;
         }
         return _loc2_;
      }
      
      public static function createSingleItem(param1:int) : ItemData
      {
         var _loc2_:ItemData = null;
         var _loc3_:int = ItemType.getTypeFromId(param1);
         switch(_loc3_)
         {
            case ItemType.EQUIPPED:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.ZhuangBeiPlayer:
               _loc2_ = new EqpData(param1);
               break;
            case ItemType.ZhuangBeiPet:
               _loc2_ = new EqpData(param1);
               break;
            case ItemType.XiaoHaoHp:
               _loc2_ = new ConsumeData(param1);
               break;
            case ItemType.XiaoHaoMp:
               _loc2_ = new ConsumeData(param1);
               break;
            case ItemType.XiaoHaoHuoli:
               _loc2_ = new ConsumeData(param1);
               break;
            case ItemType.JiNengShuPlayer:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.JiNengShuPet:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.JiNengCanJuanPlayer:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.JiNengCanJuanPet:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.RenWuWuPin:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.LiBao:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.CaiLiao:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.BaoShi:
               _loc2_ = new StoneData(param1);
               break;
            case ItemType.SheLiZi:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.TeShuWuPin:
               _loc2_ = new TeshuWupinData(param1);
               break;
            case ItemType.FuZhuWuPin:
               _loc2_ = new ItemData(param1);
               break;
            case ItemType.HunJie:
               _loc2_ = new HunjieData(param1);
               break;
            case ItemType.LIngQi:
               _loc2_ = new LingQiData(param1);
               break;
            case ItemType.RenJu:
               _loc2_ = new RenJuData(param1);
               break;
            default:
               _loc2_ = new ItemData(param1);
         }
         return _loc2_;
      }
      
      public static function createInitShenQitems(param1:ItemList) : Array
      {
         var _loc3_:IItem = null;
         var _loc4_:ShenqiData = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in param1)
         {
            _loc4_ = new ShenqiData(_loc3_.itemId);
            _loc4_.position = _loc3_.position;
            _loc4_.expiration = _loc3_.expiration;
            _loc4_.canTrade = _loc3_.canTrade == 1;
            _loc4_.updateChangeData(_loc3_ as ShenQi);
            _loc2_.push(_loc4_);
         }
         return _loc2_;
      }
      
      public static function getStrengthState(param1:int) : Boolean
      {
         if(param1 >= 10)
         {
            return true;
         }
         return false;
      }
      
      public static function isItemAHuiZhangShi(param1:int) : Boolean
      {
         var _loc2_:String = null;
         if(ItemType.isItemABaoShi(param1))
         {
            _loc2_ = param1.toString().substr(0,3);
            if(_loc2_ == "132")
            {
               return true;
            }
         }
         return false;
      }
      
      public static function createSingleEqpedItems(param1:IEquip) : EqpData
      {
         var _loc2_:EqpData = new EqpData(param1.itemId);
         _loc2_.equipmentPosition = param1.position;
         _loc2_.expiration = param1.expiration;
         _loc2_.canTrade = param1.canTrade == 1;
         return _loc2_;
      }
      
      public static function wrap2ItemData(param1:*, param2:int = 0, param3:Array = null) : ItemData
      {
         return IItem2ItemData(param1);
      }
      
      public static function getNextEffectText(param1:String, param2:int, param3:Array) : String
      {
         var _loc5_:Object = null;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(param1 == ItemFactory.SERIES_EQUIP_DAT_NAMES[0] || param2 == 12)
         {
            return "";
         }
         param2++;
         var _loc4_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc6_:String = "";
         _loc5_ = ObjectAccessor.getFromObject(_loc4_,["taozhuang",param1]);
         if(_loc5_)
         {
            _loc7_ = param2 > 0 ? ObjectAccessor.getFromObject(_loc4_,["taozhuang","values","" + param2]) + "" : "0";
            _loc8_ = _loc7_.indexOf(".");
            if(_loc8_ != -1)
            {
               _loc7_ = _loc7_.substring(0,_loc8_) + _loc7_.substr(_loc8_,2);
            }
            _loc9_ = 0;
            while(_loc9_ < 10)
            {
               if(!_loc5_.hasOwnProperty(_loc9_ + ""))
               {
                  break;
               }
               _loc6_ += SUB_ATTR_TYPE_NAMES[SUB_ATTR_TYPE_EN_NAMES.indexOf(_loc5_[_loc9_ + ""].type)] + _loc7_ + "%  +" + int(getAttributeValue(param3,gerEffectValue(_loc5_[_loc9_ + ""].type)) * (Number(_loc7_) / 100)) + "<br/>";
               _loc9_++;
            }
         }
         return _loc6_;
      }
      
      public static function isItemABaoShi(param1:int) : Boolean
      {
         var _loc2_:String = null;
         if(ItemType.isItemABaoShi(param1))
         {
            _loc2_ = param1.toString().substr(0,3);
            if(_loc2_ == "130")
            {
               return true;
            }
         }
         return false;
      }
      
      public static function getAttributeValue(param1:Array, param2:int) : int
      {
         var _loc3_:int = 0;
         var _loc6_:EqpData = null;
         var _loc4_:int = int(param1.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = param1[_loc5_];
            _loc3_ += _loc6_.getSubArrValue(param2);
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function isSameStage(param1:Array) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:EqpData = null;
         if(Boolean(param1) && param1.length == TOTAL_EQUIP_COUNT)
         {
            _loc2_ = int(param1[0].stage);
            for each(_loc3_ in param1)
            {
               if(_loc3_.stage != _loc2_)
               {
                  return false;
               }
            }
            return true;
         }
         return false;
      }
      
      public static function isAllPurple(param1:Array) : Boolean
      {
         var _loc2_:EqpData = null;
         if(Boolean(param1) && param1.length == TOTAL_EQUIP_COUNT)
         {
            for each(_loc2_ in param1)
            {
               if(_loc2_.aptitude != CocoEquip.APTITUDE_PURPLE && _loc2_.aptitude != CocoEquip.APTITUDE_ORANGE)
               {
                  return false;
               }
            }
            return true;
         }
         return false;
      }
      
      public static function createInitEqpedItemsArr(param1:Array) : Array
      {
         var _loc3_:CocoEquip = null;
         var _loc4_:EqpData = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in param1)
         {
            _loc4_ = getEqpItemData(_loc3_);
            _loc2_.push(_loc4_);
         }
         return _loc2_;
      }
      
      public static function IItem2ItemData(param1:IItem) : ItemData
      {
         if(!param1)
         {
            return null;
         }
         var _loc2_:ItemData = null;
         var _loc3_:int = ItemType.getTypeFromId(param1.itemId);
         switch(_loc3_)
         {
            case ItemType.ZhuangBeiPlayer:
            case ItemType.ZhuangBeiPet:
               _loc2_ = new EqpData(param1.itemId);
               _loc2_.updateChangeData(param1 as CocoEquip);
               break;
            case ItemType.XiaoHaoHp:
               _loc2_ = new ConsumeData(param1.itemId);
               break;
            case ItemType.XiaoHaoMp:
               _loc2_ = new ConsumeData(param1.itemId);
               break;
            case ItemType.XiaoHaoHuoli:
               _loc2_ = new ConsumeData(param1.itemId);
               break;
            case ItemType.BaoShi:
               _loc2_ = new StoneData(param1.itemId);
               break;
            case ItemType.TeShuWuPin:
               _loc2_ = new TeshuWupinData(param1.itemId);
               break;
            case ItemType.ShenQi:
               _loc2_ = new ShenqiData(param1.itemId);
               _loc2_.updateChangeData(param1 as ShenQi);
               break;
            case ItemType.HunJie:
               _loc2_ = new HunjieData(param1.itemId);
               _loc2_.updateChangeData(param1 as CoupleRing);
               break;
            case ItemType.LIngQi:
               _loc2_ = new LingQiData(param1.itemId);
               _loc2_.updateChangeData(param1 as LingQi);
               break;
            case ItemType.RenJu:
               _loc2_ = new RenJuData(param1.itemId);
               _loc2_.updateChangeData(param1 as RenJu);
               break;
            default:
               _loc2_ = new ItemData(param1.itemId);
         }
         if(_loc2_ != null)
         {
            _loc2_.moneyType = param1.moneyType;
            _loc2_.count = param1.quantity;
            _loc2_.id = param1.itemId;
            _loc2_.position = param1.position;
            _loc2_.uniqueId = param1.uniqueId;
            _loc2_.expiration = param1.expiration;
            _loc2_.canTrade = param1.canTrade == 1;
            _loc2_.crashTime = param1.crash;
         }
         return _loc2_;
      }
      
      public static function getEquipUpgradeItemData(param1:EqpData) : EqpData
      {
         var _loc6_:int = 0;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         if(param1.nextId == 0)
         {
            return null;
         }
         var _loc2_:EqpData = new EqpData(param1.nextId);
         _loc2_.stage = param1.stage + 1;
         _loc2_.aptitude = param1.aptitude;
         _loc2_.strengthLevel = param1.strengthLevel;
         _loc2_.strengthInfo = param1.strengthInfo;
         _loc2_.baseAttrType = param1.baseAttrType;
         _loc2_.inlayList = param1.inlayList;
         _loc2_.carve_id = param1.carve_id;
         _loc2_.carve_type = param1.carve_type;
         _loc2_.carve_value = param1.carve_value;
         _loc2_.forgeAdditiveRatio = param1.forgeAdditiveRatio;
         _loc2_.taleAttrType = param1.taleAttrType;
         _loc2_.taleAttrValue = param1.taleAttrValue;
         var _loc3_:String = EquipItemType.getTypeNameFromId(param1.id);
         var _loc4_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc4_,["basic",_loc3_,"stage" + _loc2_.stage]);
         if(_loc5_)
         {
            _loc2_.endure = _loc2_.maxEndure = int(_loc5_.endure);
            _loc2_.baseAttrValue = int(_loc5_.attribute);
            _loc2_.bornAttrValue = Math.round(param1.bornAttrValue / param1.baseAttrValue * _loc2_.baseAttrValue);
            _loc2_.strengthValue = Math.round(param1.strengthValue / param1.baseAttrValue * _loc2_.baseAttrValue);
            _loc6_ = param1.plusAttrList ? int(param1.plusAttrList.length) : 0;
            _loc7_ = [];
            _loc8_ = 0;
            while(_loc8_ < _loc6_)
            {
               _loc9_ = param1.plusAttrList[_loc8_];
               _loc10_ = new Object();
               _loc10_.subAttrType = _loc9_.subAttrType;
               _loc11_ = getEquipMaxPropValue(param1.id,param1.stage,_loc9_.subAttrType);
               _loc12_ = getEquipMaxPropValue(_loc2_.id,_loc2_.stage,_loc9_.subAttrType);
               _loc10_.subArrtValue = Math.round(_loc9_.subArrtValue / _loc11_ * _loc12_);
               _loc7_.push(_loc10_);
               _loc8_++;
            }
            _loc2_.plusAttrList = _loc7_;
         }
         return _loc2_;
      }
      
      public static function getMPItems() : Array
      {
         var _loc1_:ConsumeData = null;
         var _loc3_:IItem = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in API.dataCenter.commonItems)
         {
            if(ItemType.isItemXiaoHaoMp(_loc3_.itemId))
            {
               _loc1_ = IItem2ItemData(_loc3_) as ConsumeData;
               if(_loc1_.isFitMe())
               {
                  _loc2_.push(_loc1_);
               }
            }
         }
         return _loc2_;
      }
      
      public static function isFullStar(param1:Array) : Boolean
      {
         var _loc2_:EqpData = null;
         if(Boolean(param1) && param1.length == TOTAL_EQUIP_COUNT)
         {
            for each(_loc2_ in param1)
            {
               if(!getStrengthState(_loc2_.strengthLevel))
               {
                  return false;
               }
            }
            return true;
         }
         return false;
      }
      
      public static function getArrrTypeIndex(param1:String) : int
      {
         switch(param1)
         {
            case "atk":
               return 4;
            case "def":
               return 5;
            case "maxhp":
               return 1;
            case "avd":
               return 7;
            default:
               return 0;
         }
      }
      
      public static function getEffectText(param1:String, param2:int, param3:Array) : String
      {
         var _loc5_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:* = null;
         var _loc9_:int = 0;
         var _loc4_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc6_:String = "";
         _loc5_ = ObjectAccessor.getFromObject(_loc4_,["taozhuang",param1]);
         if(_loc5_)
         {
            _loc7_ = 0;
            while(_loc7_ < 10)
            {
               if(!_loc5_.hasOwnProperty(_loc7_ + ""))
               {
                  break;
               }
               _loc8_ = "";
               if(param1 == ItemFactory.SERIES_EQUIP_DAT_NAMES[0])
               {
                  _loc8_ = _loc5_[_loc7_ + ""].valueProb * param2 + "";
               }
               else
               {
                  _loc8_ = param2 > 0 ? ObjectAccessor.getFromObject(_loc4_,["taozhuang","values","" + param2]) + "" : "0";
               }
               _loc9_ = int(_loc8_.indexOf("."));
               if(_loc9_ != -1)
               {
                  _loc8_ = _loc8_.substring(0,_loc9_) + _loc8_.substr(_loc9_,2);
               }
               _loc6_ += SUB_ATTR_TYPE_NAMES[SUB_ATTR_TYPE_EN_NAMES.indexOf(_loc5_[_loc7_ + ""].type)] + _loc8_ + "%  +" + int(getAttributeValue(param3,gerEffectValue(_loc5_[_loc7_ + ""].type)) * (Number(_loc8_) / 100)) + "<br/>";
               _loc7_++;
            }
         }
         return _loc6_;
      }
      
      public static function getFullStarCount(param1:Array) : int
      {
         var _loc3_:EqpData = null;
         var _loc2_:int = 0;
         if(param1)
         {
            for each(_loc3_ in param1)
            {
               if(ItemType.isItemAPlayerZhuangBei(_loc3_.id) && getStrengthState(_loc3_.strengthLevel) && !ItemType.isItemAShiZhuang(_loc3_.id) && !ItemFactory.isItemAYuLian(_loc3_.id) && !ItemFactory.isItemAHuiZhang(_loc3_.id))
               {
                  _loc2_++;
               }
            }
            return _loc2_;
         }
         return _loc2_;
      }
      
      public static function cashItemListToArray(param1:Array) : Array
      {
         var _loc3_:* = undefined;
         var _loc2_:Array = [];
         for each(_loc3_ in param1)
         {
            _loc2_.push(cashItemToItemData(_loc3_));
         }
         return _loc2_;
      }
      
      public static function getPlusAttrList(param1:int, param2:int) : Array
      {
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         var _loc3_:String = EquipItemType.getTypeNameFromId(param1);
         var _loc4_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc4_,["plus","stage" + param2]);
         var _loc6_:Array = [];
         if(_loc5_)
         {
            _loc7_ = _loc5_[_loc3_];
            for each(_loc8_ in _loc7_)
            {
               _loc9_ = {};
               _loc9_.subAttrType = SUB_ATTR_TYPES[SUB_ATTR_TYPE_EN_NAMES.indexOf(_loc8_.type)];
               _loc9_.subArrtValue = int(_loc8_.valueFrom);
               _loc9_.subArrtMax = int(_loc8_.valueTo);
               _loc6_.push(_loc9_);
            }
         }
         return _loc6_;
      }
      
      public static function isItemAYuLian(param1:int) : Boolean
      {
         var _loc2_:int = EquipmentPosition.getItemEquipPosition(param1);
         if(_loc2_ == EquipmentPosition.EquipS1)
         {
            return true;
         }
         return false;
      }
      
      public static function getEquipMaxPropValue(param1:int, param2:int, param3:int) : int
      {
         var _loc6_:Object = null;
         var _loc4_:Object = StringTool.getPlusPositionConfig(param2,EquipmentPosition.getAttriNameFromPos(EquipmentPosition.getItemEquipPosition(param1)));
         var _loc5_:String = ItemFactory.SUB_ATTR_TYPE_EN_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(param3)];
         for each(_loc6_ in _loc4_)
         {
            if(_loc6_.type == _loc5_)
            {
               return _loc6_.valueTo;
            }
         }
         return 0;
      }
      
      public static function isItemAGouYu(param1:int) : Boolean
      {
         var _loc2_:String = null;
         if(ItemType.isItemABaoShi(param1))
         {
            _loc2_ = param1.toString().substr(0,3);
            if(_loc2_ == "131")
            {
               return true;
            }
         }
         return false;
      }
      
      public static function createInitLingQiItems(param1:ItemList) : Array
      {
         var _loc3_:IItem = null;
         var _loc4_:LingQiData = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in param1)
         {
            _loc4_ = new LingQiData(_loc3_.itemId);
            _loc4_.position = _loc3_.position;
            _loc4_.expiration = _loc3_.expiration;
            _loc4_.canTrade = _loc3_.canTrade == 1;
            _loc4_.updateChangeData(_loc3_ as LingQi);
            _loc2_.push(_loc4_);
         }
         return _loc2_;
      }
      
      public static function createInitRenJuItems(param1:ItemList) : Array
      {
         var _loc3_:IItem = null;
         var _loc4_:RenJuData = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in param1)
         {
            _loc4_ = new RenJuData(_loc3_.itemId);
            _loc4_.position = _loc3_.position;
            _loc4_.expiration = _loc3_.expiration;
            _loc4_.canTrade = _loc3_.canTrade == 1;
            _loc4_.updateChangeData(_loc3_ as RenJu);
            _loc2_.push(_loc4_);
         }
         return _loc2_;
      }
      
      public static function getInlayState(param1:Array) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(param1.length >= 5)
         {
            _loc2_ = int(param1.length);
            _loc3_ = 0;
            for each(_loc4_ in param1)
            {
               if(_loc2_ == 5)
               {
                  if(_loc4_.stoneLevel < 6)
                  {
                     return false;
                  }
               }
               else if(_loc4_.stoneLevel < 6)
               {
                  if(++_loc3_ > 1)
                  {
                     return false;
                  }
               }
            }
            return true;
         }
         return false;
      }
      
      public static function createInitEqpedItems(param1:ItemList) : Array
      {
         var _loc3_:CocoEquip = null;
         var _loc4_:EqpData = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in param1)
         {
            _loc4_ = getEqpItemData(_loc3_);
            _loc2_.push(_loc4_);
         }
         return _loc2_;
      }
      
      public static function getHuiZhangUpgradeItemData(param1:EqpData) : EqpData
      {
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:String = null;
         var _loc12_:String = null;
         if(param1.nextId == 0)
         {
            return null;
         }
         var _loc2_:EqpData = new EqpData(param1.nextId);
         _loc2_.stage = param1.stage + 1;
         _loc2_.aptitude = param1.aptitude;
         _loc2_.strengthLevel = param1.strengthLevel;
         _loc2_.strengthInfo = param1.strengthInfo;
         _loc2_.baseAttrType = param1.baseAttrType;
         _loc2_.inlayList = param1.inlayList;
         _loc2_.carve_id = param1.carve_id;
         _loc2_.carve_type = param1.carve_type;
         _loc2_.carve_value = param1.carve_value;
         _loc2_.forgeAdditiveRatio = param1.forgeAdditiveRatio;
         _loc2_.taleAttrType = param1.taleAttrType;
         _loc2_.taleAttrValue = param1.taleAttrValue;
         _loc2_.endure = param1.endure;
         _loc2_.maxEndure = param1.maxEndure;
         _loc2_.baseAttrValue = param1.baseAttrValue;
         _loc2_.bornAttrValue = param1.bornAttrValue;
         _loc2_.strengthValue = param1.strengthValue;
         var _loc3_:Object = ImgUtil.getImg(ImgType.ZhuangBei,param1.nextId);
         var _loc4_:String = ObjectAccessor.getFromObject(_loc3_,["info","addAttr"]);
         var _loc5_:Array = _loc4_.split(";");
         var _loc6_:int = int(_loc5_.length);
         var _loc7_:Array = [];
         var _loc8_:int = 0;
         while(_loc8_ < _loc6_)
         {
            _loc9_ = param1.plusAttrList[_loc8_];
            _loc10_ = new Object();
            _loc11_ = _loc5_[_loc8_];
            _loc12_ = _loc11_.substring(0,_loc11_.indexOf(":"));
            _loc10_.subAttrType = getArrrTypeIndex(_loc12_);
            _loc10_.subArrtValue = int(_loc11_.substring(_loc11_.indexOf(":") + 1,_loc11_.length));
            _loc7_.push(_loc10_);
            _loc8_++;
         }
         _loc2_.plusAttrList = _loc7_;
         return _loc2_;
      }
      
      public static function createInitItems(param1:Number, param2:Number, param3:int, param4:ItemList) : Object
      {
         var _loc6_:ItemData = null;
         var _loc7_:IItem = null;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc5_:Array = [{
            "name":LangUtil.get("ONE"),
            "items":[]
         },{
            "name":LangUtil.get("TWO"),
            "items":[]
         },{
            "name":LangUtil.get("THREE"),
            "items":[]
         },{
            "name":LangUtil.get("FOUR"),
            "items":[]
         },{
            "name":LangUtil.get("FIVE"),
            "items":[]
         },{
            "name":LangUtil.get("SIX"),
            "items":[]
         },{
            "name":LangUtil.get("SEVEN"),
            "items":[]
         },{
            "name":LangUtil.get("EIGHT"),
            "items":[]
         },{
            "name":LangUtil.get("NINE"),
            "items":[]
         }];
         for each(_loc7_ in param4)
         {
            _loc11_ = ItemType.getTypeFromId(_loc7_.itemId);
            switch(_loc11_)
            {
               case ItemType.ZhuangBeiPlayer:
                  _loc6_ = new EqpData(_loc7_.itemId);
                  _loc6_.moneyType = _loc7_.moneyType;
                  _loc6_.updateChangeData(_loc7_ as CocoEquip);
                  break;
               case ItemType.HunJie:
                  _loc6_ = new HunjieData(_loc7_.itemId);
                  _loc6_.updateChangeData(_loc7_ as CoupleRing);
                  break;
               case ItemType.LIngQi:
                  _loc6_ = new LingQiData(_loc7_.itemId);
                  _loc6_.updateChangeData(_loc7_ as LingQi);
                  break;
               case ItemType.RenJu:
                  _loc6_ = new RenJuData(_loc7_.itemId);
                  _loc6_.updateChangeData(_loc7_ as RenJu);
                  break;
               case ItemType.ZhuangBeiPet:
                  _loc6_ = new EqpData(_loc7_.itemId);
                  _loc6_.moneyType = _loc7_.moneyType;
                  _loc6_.updateChangeData(_loc7_ as CocoEquip);
                  break;
               case ItemType.XiaoHaoHp:
                  _loc6_ = new ConsumeData(_loc7_.itemId);
                  break;
               case ItemType.XiaoHaoMp:
                  _loc6_ = new ConsumeData(_loc7_.itemId);
                  break;
               case ItemType.XiaoHaoHuoli:
                  _loc6_ = new ConsumeData(_loc7_.itemId);
                  break;
               case ItemType.TeShuWuPin:
                  _loc6_ = new TeshuWupinData(_loc7_.itemId);
                  break;
               case ItemType.BaoShi:
                  _loc6_ = new StoneData(_loc7_.itemId);
                  break;
               default:
                  _loc6_ = new ItemData(_loc7_.itemId);
                  _loc6_.category = _loc11_;
            }
            _loc6_.moneyType = _loc7_.moneyType;
            _loc6_.position = _loc7_.position;
            _loc6_.count = _loc7_.quantity;
            _loc6_.uniqueId = _loc7_.uniqueId;
            _loc6_.expiration = _loc7_.expiration;
            _loc6_.canTrade = _loc7_.canTrade == 1;
            _loc6_.crashTime = _loc7_.crash;
            if(_loc7_.position > 0)
            {
               _loc12_ = Math.ceil(_loc7_.position / 100);
               _loc5_[_loc12_ - 1].items.push(_loc6_);
            }
         }
         _loc8_ = {
            "groups":[],
            "goldCoin":param1,
            "bindGoldCoin":param2,
            "commonSlots":param3,
            "itemCount":param4.length
         };
         _loc9_ = Math.ceil(param3 / 100);
         _loc10_ = 0;
         while(_loc10_ < _loc9_)
         {
            _loc8_.groups.push({
               "name":_loc5_[_loc10_].name,
               "items":_loc5_[_loc10_].items
            });
            _loc10_++;
         }
         return _loc8_;
      }
      
      public static function ItemList2Array(param1:ItemList) : Array
      {
         var _loc3_:IItem = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in param1)
         {
            _loc2_.push(_loc3_);
         }
         return _loc2_.map(wrap2ItemData);
      }
      
      public static function gerEffectValue(param1:String) : int
      {
         return SUB_ATTR_TYPES[SUB_ATTR_TYPE_EN_NAMES.indexOf(param1)];
      }
      
      public static function getPurpleCount(param1:Array) : int
      {
         var _loc3_:EqpData = null;
         var _loc2_:int = 0;
         if(param1)
         {
            for each(_loc3_ in param1)
            {
               if(ItemType.isItemAPlayerZhuangBei(_loc3_.id) && (_loc3_.aptitude == CocoEquip.APTITUDE_PURPLE || _loc3_.aptitude == CocoEquip.APTITUDE_ORANGE) && !ItemType.isItemAShiZhuang(_loc3_.id) && !ItemFactory.isItemAYuLian(_loc3_.id) && !ItemFactory.isItemAHuiZhang(_loc3_.id))
               {
                  _loc2_++;
               }
            }
            return _loc2_;
         }
         return _loc2_;
      }
      
      public static function cashItemToItemData(param1:*) : ItemData
      {
         var _loc2_:ItemData = null;
         if(param1 is CashItemInfo)
         {
            _loc2_ = createSingleItem(param1.itemid);
            _loc2_.cashItemInfo = param1;
            _loc2_.price = param1.nowPrice;
            _loc2_.isBuyPrice = true;
         }
         else if(param1 is ShoppingCarItemInfo)
         {
            _loc2_ = createSingleItem(param1.cashItem.itemid);
            _loc2_.shoppingCarItemInfo = param1;
            _loc2_.price = param1.cashItem.nowPrice;
            _loc2_.isBuyPrice = true;
         }
         else if(param1 is TradedCashItemInfo)
         {
            _loc2_ = createSingleItem(param1.itemid);
            _loc2_.tradedCashItemInfo = param1;
         }
         return _loc2_;
      }
   }
}

