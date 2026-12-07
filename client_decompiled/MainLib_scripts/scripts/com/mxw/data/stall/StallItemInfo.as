package com.mxw.data.stall
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoItem;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.CoupleRing;
   import flash.utils.ByteArray;
   
   public dynamic class StallItemInfo implements ISerializable
   {
      
      public var item:CocoItem = null;
      
      public var characterid:int = 0;
      
      public var name:String = null;
      
      public var money:StallMoneyItem = null;
      
      public var uid:int = 0;
      
      public var cash:int = 0;
      
      public var point:int = 0;
      
      public var type:int = 0;
      
      public function StallItemInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:CocoPet = null;
         var _loc3_:int = 0;
         var _loc4_:CocoEquip = null;
         var _loc5_:CoupleRing = null;
         var _loc6_:CocoItem = null;
         this.uid = param1.readInt();
         this.characterid = param1.readInt();
         this.type = param1.readInt();
         this.name = param1.readUTF();
         this.point = param1.readInt();
         this.cash = param1.readInt();
         if(this.type == CocoItem.MONEY_ITEM)
         {
            this.money = new StallMoneyItem();
            this.money.decode(param1);
         }
         else if(this.type == CocoItem.PET)
         {
            _loc2_ = new CocoPet();
            _loc2_.decode(param1);
            this.item = _loc2_;
         }
         else
         {
            _loc3_ = param1.readByte();
            if(_loc3_ == CocoItem.EQUIP)
            {
               _loc4_ = new CocoEquip();
               _loc4_.decode(param1);
               this.item = _loc4_;
            }
            else if(_loc3_ == CocoItem.COUPLE_RING)
            {
               _loc5_ = new CoupleRing();
               _loc5_.decode(param1);
               this.item = _loc5_;
            }
            else
            {
               _loc6_ = new CocoItem();
               _loc6_.decode(param1);
               this.item = _loc6_;
            }
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

