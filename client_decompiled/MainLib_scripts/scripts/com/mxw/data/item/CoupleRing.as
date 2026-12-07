package com.mxw.data.item
{
   import flash.utils.ByteArray;
   
   public class CoupleRing extends CocoItem
   {
      
      public var createTime:int = 0;
      
      public var coupleName:String = null;
      
      public function CoupleRing(param1:int = 0, param2:int = 0)
      {
         super(param1,param2,1);
      }
      
      override public function get type() : int
      {
         return CocoItem.COUPLE_RING;
      }
      
      override public function clone() : IItem
      {
         var _loc1_:CoupleRing = new CoupleRing(this.itemId,this.position);
         _loc1_.moneyType_ = this.moneyType_;
         _loc1_.canTrade_ = this.canTrade_;
         _loc1_.createTime = this.createTime;
         _loc1_.coupleName = this.coupleName;
         return _loc1_;
      }
      
      override public function decode(param1:ByteArray) : void
      {
         super.decode(param1);
         this.createTime = param1.readInt();
         this.coupleName = param1.readUTF();
      }
      
      override public function encode(param1:ByteArray) : void
      {
         super.encode(param1);
      }
   }
}

