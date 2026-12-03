package com.mxw.data.item
{
   import com.mxw.data.attribute.LingQiFuJiaAttInfo;
   import flash.utils.ByteArray;
   
   public class RenJu extends CocoItem
   {
      
      public var plusAttrList:Array;
      
      public function RenJu(param1:int = 0, param2:int = 0)
      {
         super(param1,param2,1);
      }
      
      override public function encode(param1:ByteArray) : void
      {
         super.encode(param1);
      }
      
      override public function get type() : int
      {
         return CocoItem.REN_JU;
      }
      
      override public function clone() : IItem
      {
         var _loc1_:RenJu = null;
         var _loc3_:LingQiFuJiaAttInfo = null;
         var _loc4_:LingQiFuJiaAttInfo = null;
         _loc1_ = new RenJu(this.itemId,this.position);
         _loc1_.moneyType_ = this.moneyType_;
         _loc1_.canTrade_ = this.canTrade_;
         var _loc2_:int = 0;
         _loc1_.plusAttrList = new Array();
         _loc2_ = 0;
         while(Boolean(this.plusAttrList) && _loc2_ < this.plusAttrList.length)
         {
            _loc4_ = this.plusAttrList[_loc2_] as LingQiFuJiaAttInfo;
            _loc3_ = new LingQiFuJiaAttInfo();
            _loc3_.subAttrType = _loc4_.subAttrType;
            _loc3_.subArrtValue = _loc4_.subArrtValue;
            _loc1_.plusAttrList.push(_loc3_);
            _loc2_++;
         }
         return _loc1_;
      }
      
      override public function decode(param1:ByteArray) : void
      {
         var _loc4_:LingQiFuJiaAttInfo = null;
         super.decode(param1);
         var _loc2_:int = 0;
         var _loc3_:int = param1.readInt();
         this.plusAttrList = new Array();
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc4_ = new LingQiFuJiaAttInfo();
            _loc4_.subAttrType = param1.readInt();
            _loc4_.subArrtValue = param1.readInt();
            this.plusAttrList.push(_loc4_);
            _loc2_++;
         }
      }
   }
}

