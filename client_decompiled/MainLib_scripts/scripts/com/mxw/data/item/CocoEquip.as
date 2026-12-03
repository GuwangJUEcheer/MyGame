package com.mxw.data.item
{
   import com.mxw.data.equip.EquipInlayInfo;
   import com.mxw.data.equip.EquipPlusInfo;
   import flash.utils.ByteArray;
   
   public dynamic class CocoEquip extends CocoItem implements IEquip
   {
      
      public static const APTITUDE_WHITE:int = 1;
      
      public static const APTITUDE_BLUE:int = 2;
      
      public static const APTITUDE_GREEN:int = 3;
      
      public static const APTITUDE_PURPLE:int = 4;
      
      public static const APTITUDE_ORANGE:int = 5;
      
      public static const APTITUDE_MYTH:int = 6;
      
      public var strengthLevel:int;
      
      public var carve_value:int;
      
      public var forgeAdditiveRatio:int = 0;
      
      public var strengthInfo:Array;
      
      public var taleAttrType:int = -1;
      
      public var specialAttrList:Array;
      
      public var specialLevel:int = 0;
      
      public var specialEffectType:int = 0;
      
      public var afterimageFlag:int = 0;
      
      public var crashTime:int;
      
      public var carve_id:int;
      
      public var inlayList:Array;
      
      public var stageup120Persent:int;
      
      public var reforgeTime:int = 0;
      
      public var mythForgeType:int = 0;
      
      public var mythForgeCount:int = 0;
      
      public var mythWuxing:int = 0;
      
      public var mythSkillId:int = 0;
      
      public var mythSkillLevel:int = 0;
      
      public var mythWuxingLevel:int = 0;
      
      public var mythAttrList:Array;
      
      public var aptitude:int = 1;
      
      public var endure:int;
      
      public var baseAttrValue:int;
      
      public var maxEndure:int = 0;
      
      public var carve_type:int;
      
      public var strengthValue:int;
      
      public var plusAttrList:Array;
      
      public var taleAttrValue:int = 0;
      
      public var baseAttrType:int = 4;
      
      public var bornAttrValue:int;
      
      public function CocoEquip(param1:int = 0, param2:int = 0)
      {
         super(param1,param2,1);
      }
      
      public static function normalizeAptitude(param1:int) : int
      {
         if(param1 > APTITUDE_ORANGE)
         {
            return APTITUDE_MYTH;
         }
         return param1;
      }
      
      public function getSubArrValue(param1:int) : int
      {
         var _loc4_:EquipPlusInfo = null;
         var _loc5_:EquipInlayInfo = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(param1 == this.baseAttrType)
         {
            _loc2_ += this.baseAttrValue;
            _loc2_ += this.bornAttrValue;
            _loc2_ += this.strengthValue;
         }
         _loc3_ = 0;
         while(_loc3_ < this.plusAttrList.length)
         {
            _loc4_ = this.plusAttrList[_loc3_] as EquipPlusInfo;
            if(_loc4_.subAttrType == param1)
            {
               _loc2_ += _loc4_.subArrtValue;
            }
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this.inlayList.length)
         {
            _loc5_ = this.inlayList[_loc3_] as EquipInlayInfo;
            if(_loc5_.attrType == param1)
            {
               _loc2_ += _loc5_.attrValue;
            }
            _loc3_++;
         }
         if(this.carve_id > 0 && this.carve_type == param1)
         {
            _loc2_ += this.carve_value;
         }
         return _loc2_;
      }
      
      override public function get type() : int
      {
         return CocoItem.EQUIP;
      }
      
      override public function encode(param1:ByteArray) : void
      {
         super.encode(param1);
      }
      
      override public function clone() : IItem
      {
         var _loc1_:CocoEquip = null;
         var _loc3_:EquipPlusInfo = null;
         var _loc4_:EquipPlusInfo = null;
         var _loc5_:EquipInlayInfo = null;
         var _loc6_:EquipInlayInfo = null;
         var _loc7_:Boolean = false;
         _loc1_ = new CocoEquip(this.itemId,this.position);
         _loc1_.moneyType_ = this.moneyType_;
         _loc1_.canTrade_ = this.canTrade_;
         var _loc2_:int = 0;
         _loc1_.aptitude = this.aptitude;
         _loc1_.maxEndure = this.maxEndure;
         _loc1_.endure = this.endure;
         _loc1_.baseAttrType = this.baseAttrType;
         _loc1_.baseAttrValue = this.baseAttrValue;
         _loc1_.bornAttrValue = this.bornAttrValue;
         _loc1_.strengthValue = this.strengthValue;
         _loc1_.plusAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < this.plusAttrList.length)
         {
            _loc3_ = this.plusAttrList[_loc2_] as EquipPlusInfo;
            _loc4_ = new EquipPlusInfo();
            _loc4_.subAttrType = _loc3_.subAttrType;
            _loc4_.subArrtValue = _loc3_.subArrtValue;
            _loc1_.plusAttrList.push(_loc4_);
            _loc2_++;
         }
         _loc1_.forgeAdditiveRatio = this.forgeAdditiveRatio;
         _loc1_.taleAttrType = this.taleAttrType;
         _loc1_.taleAttrValue = this.taleAttrValue;
         _loc1_.specialAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < this.specialAttrList.length)
         {
            _loc3_ = this.specialAttrList[_loc2_] as EquipPlusInfo;
            _loc4_ = new EquipPlusInfo();
            _loc4_.subAttrType = _loc3_.subAttrType;
            _loc4_.subArrtValue = _loc3_.subArrtValue;
            _loc1_.specialAttrList.push(_loc4_);
            _loc2_++;
         }
         _loc1_.specialLevel = this.specialLevel;
         _loc1_.specialEffectType = this.specialEffectType;
         _loc1_.afterimageFlag = this.afterimageFlag;
         _loc1_.inlayList = new Array();
         _loc2_ = 0;
         while(_loc2_ < this.inlayList.length)
         {
            _loc5_ = this.plusAttrList[_loc2_] as EquipInlayInfo;
            _loc6_ = new EquipInlayInfo();
            _loc6_.stoneId = _loc5_.stoneId;
            _loc6_.stoneLevel = _loc5_.stoneLevel;
            _loc6_.attrType = _loc5_.attrType;
            _loc6_.skillId = _loc5_.skillId;
            _loc6_.attrValue = _loc5_.attrValue;
            _loc1_.inlayList.push(_loc6_);
            _loc2_++;
         }
         _loc1_.strengthLevel = this.strengthLevel;
         _loc1_.strengthInfo = new Array();
         _loc2_ = 0;
         while(_loc2_ < this.strengthInfo.length)
         {
            _loc7_ = this.strengthInfo[_loc2_] as Boolean;
            _loc1_.strengthInfo.push(_loc7_);
            _loc2_++;
         }
         _loc1_.crashTime = this.crashTime;
         _loc1_.carve_id = this.carve_id;
         _loc1_.carve_type = this.carve_type;
         _loc1_.carve_value = this.carve_value;
         _loc1_.stageup120Persent = this.stageup120Persent;
         _loc1_.reforgeTime = this.reforgeTime;
         _loc1_.mythForgeType = this.mythForgeType;
         _loc1_.mythForgeCount = this.mythForgeCount;
         _loc1_.mythWuxing = this.mythWuxing;
         _loc1_.mythSkillId = this.mythSkillId;
         _loc1_.mythSkillLevel = this.mythSkillLevel;
         _loc1_.mythWuxingLevel = this.mythWuxingLevel;
         _loc1_.mythAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < this.mythAttrList.length)
         {
            _loc3_ = this.mythAttrList[_loc2_] as EquipPlusInfo;
            _loc4_ = new EquipPlusInfo();
            _loc4_.subAttrType = _loc3_.subAttrType;
            _loc4_.subArrtValue = _loc3_.subArrtValue;
            _loc1_.mythAttrList.push(_loc4_);
            _loc2_++;
         }
         return _loc1_;
      }
      
      override public function get crash() : int
      {
         return this.crashTime;
      }
      
      override public function decode(param1:ByteArray) : void
      {
         var _loc6_:EquipPlusInfo = null;
         var _loc7_:EquipInlayInfo = null;
         var _loc8_:Boolean = false;
         super.decode(param1);
         var _loc2_:int = 0;
         this.aptitude = normalizeAptitude(param1.readInt());
         this.maxEndure = param1.readInt();
         this.endure = param1.readInt();
         this.baseAttrType = param1.readInt();
         this.baseAttrValue = param1.readInt();
         this.bornAttrValue = param1.readInt();
         this.strengthValue = param1.readInt();
         var _loc3_:int = param1.readInt();
         this.plusAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc6_ = new EquipPlusInfo();
            _loc6_.subAttrType = param1.readInt();
            _loc6_.subArrtValue = param1.readInt();
            this.plusAttrList.push(_loc6_);
            _loc2_++;
         }
         this.taleAttrType = param1.readInt();
         this.taleAttrValue = param1.readInt();
         var _loc9_:int = param1.readInt();
         this.specialAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < _loc9_)
         {
            _loc6_ = new EquipPlusInfo();
            _loc6_.subAttrType = param1.readInt();
            _loc6_.subArrtValue = param1.readInt();
            this.specialAttrList.push(_loc6_);
            _loc2_++;
         }
         this.specialLevel = param1.readInt();
         this.specialEffectType = param1.readInt();
         this.afterimageFlag = param1.readInt();
         this.forgeAdditiveRatio = param1.readInt();
         var _loc4_:int = param1.readInt();
         this.inlayList = new Array();
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            _loc7_ = new EquipInlayInfo();
            _loc7_.stoneId = param1.readInt();
            _loc7_.stoneLevel = param1.readInt();
            _loc7_.attrType = param1.readInt();
            _loc7_.skillId = param1.readInt();
            _loc7_.attrValue = param1.readInt();
            this.inlayList.push(_loc7_);
            _loc2_++;
         }
         this.strengthLevel = param1.readInt();
         this.strengthInfo = new Array();
         var _loc5_:int = param1.readInt();
         _loc2_ = 0;
         while(_loc2_ < _loc5_)
         {
            _loc8_ = param1.readBoolean();
            this.strengthInfo.push(_loc8_);
            _loc2_++;
         }
         this.crashTime = param1.readInt();
         this.carve_id = param1.readInt();
         this.carve_type = param1.readInt();
         this.carve_value = param1.readInt();
         this.stageup120Persent = param1.readInt();
         this.reforgeTime = param1.readInt();
         this.mythForgeType = param1.readInt();
         this.mythForgeCount = param1.readInt();
         this.mythWuxing = param1.readInt();
         this.mythSkillId = param1.readInt();
         this.mythSkillLevel = param1.readInt();
         this.mythWuxingLevel = param1.readInt();
         this.mythAttrList = new Array();
         _loc3_ = param1.readInt();
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc6_ = new EquipPlusInfo();
            _loc6_.subAttrType = param1.readInt();
            _loc6_.subArrtValue = param1.readInt();
            this.mythAttrList.push(_loc6_);
            _loc2_++;
         }
      }
   }
}

