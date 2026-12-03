package com.mxw.data.item
{
   import com.mxw.data.attribute.HolyAttrInfo;
   import com.mxw.data.equip.EquipPlusInfo;
   import flash.utils.ByteArray;
   
   public class ShenQi extends CocoItem
   {
      
      public var baseAttrList:Array;
      
      public var plusAttrList:Array;
      
      public function ShenQi(param1:int = 0, param2:int = 0)
      {
         super(param1,param2,1);
      }
      
      override public function get type() : int
      {
         return CocoItem.SHEN_QI;
      }
      
      override public function clone() : IItem
      {
         var _loc1_:ShenQi = null;
         var _loc3_:EquipPlusInfo = null;
         var _loc4_:EquipPlusInfo = null;
         var _loc5_:HolyAttrInfo = null;
         var _loc6_:HolyAttrInfo = null;
         _loc1_ = new ShenQi(this.itemId,this.position);
         _loc1_.moneyType_ = this.moneyType_;
         _loc1_.canTrade_ = this.canTrade_;
         var _loc2_:int = 0;
         _loc1_.baseAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < this.baseAttrList.length)
         {
            _loc4_ = this.baseAttrList[_loc2_] as EquipPlusInfo;
            _loc3_ = new EquipPlusInfo();
            _loc3_.subAttrType = _loc4_.subAttrType;
            _loc3_.subArrtValue = _loc4_.subArrtValue;
            _loc1_.plusAttrList.push(_loc3_);
            _loc2_++;
         }
         _loc1_.plusAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < this.plusAttrList.length)
         {
            _loc6_ = this.plusAttrList[_loc2_] as HolyAttrInfo;
            _loc5_ = new HolyAttrInfo();
            _loc5_.type = _loc6_.type;
            _loc5_.value = _loc6_.value;
            _loc5_.skillId = _loc6_.skillId;
            _loc1_.plusAttrList.push(_loc3_);
            _loc2_++;
         }
         return _loc1_;
      }
      
      override public function encode(param1:ByteArray) : void
      {
         super.encode(param1);
      }
      
      override public function decode(param1:ByteArray) : void
      {
         var _loc5_:EquipPlusInfo = null;
         var _loc6_:HolyAttrInfo = null;
         super.decode(param1);
         var _loc2_:int = 0;
         var _loc3_:int = param1.readInt();
         this.baseAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc5_ = new EquipPlusInfo();
            _loc5_.subAttrType = param1.readInt();
            _loc5_.subArrtValue = param1.readInt();
            this.baseAttrList.push(_loc5_);
            _loc2_++;
         }
         var _loc4_:int = param1.readInt();
         this.plusAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            _loc6_ = new HolyAttrInfo();
            _loc6_.type = param1.readInt();
            _loc6_.value = param1.readInt();
            _loc6_.skillId = param1.readInt();
            this.plusAttrList.push(_loc6_);
            _loc2_++;
         }
      }
      
      public function getSubArrValue(param1:int) : int
      {
         var _loc4_:EquipPlusInfo = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < this.baseAttrList.length)
         {
            _loc4_ = this.baseAttrList[_loc3_] as EquipPlusInfo;
            if(_loc4_.subAttrType == param1)
            {
               _loc2_ += _loc4_.subArrtValue;
            }
            _loc3_++;
         }
         return _loc2_;
      }
   }
}

