package com.mxw.data.item
{
   import com.mxw.data.enums.CocoMoneyType;
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class CocoItem implements IItem
   {
      
      public static const EQUIP:int = 1;
      
      public static const ITEM:int = 2;
      
      public static const PET:int = 3;
      
      public static const SHEN_QI:int = 4;
      
      public static const COUPLE_RING:int = 5;
      
      public static const LING_QI:int = 6;
      
      public static const REN_JU:int = 7;
      
      public static const MONEY_ITEM:int = 10;
      
      protected var moneyType_:int;
      
      protected var owner_:String;
      
      protected var expiration_:int;
      
      protected var uniqueId_:Number;
      
      protected var stoneLevel_:int;
      
      protected var id_:int;
      
      protected var quantity_:int;
      
      protected var price_:int;
      
      protected var position_:int;
      
      protected var canTrade_:int;
      
      public function CocoItem(param1:int = 0, param2:int = 0, param3:int = 0, param4:String = "", param5:Number = 0)
      {
         super();
         this.id_ = param1;
         this.position_ = param2;
         this.quantity_ = param3;
         this.price_ = 0;
         this.moneyType_ = CocoMoneyType.POINT;
         this.canTrade_ = 0;
         this.owner_ = param4;
         this.uniqueId_ = param5;
      }
      
      public function get quantity() : int
      {
         return this.quantity_;
      }
      
      public function get itemId() : int
      {
         return this.id_;
      }
      
      public function set quantity(param1:int) : void
      {
         this.quantity_ = param1;
      }
      
      public function set price(param1:int) : void
      {
         this.price_ = param1;
      }
      
      public function get moneyType() : int
      {
         return this.moneyType_;
      }
      
      public function set itemId(param1:int) : void
      {
         this.id_ = param1;
      }
      
      public function set uniqueId(param1:Number) : void
      {
         this.uniqueId_ = param1;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function get position() : int
      {
         return this.position_;
      }
      
      public function get stoneLevel() : int
      {
         return this.stoneLevel_;
      }
      
      public function get expiration() : int
      {
         return this.expiration_;
      }
      
      public function set moneyType(param1:int) : void
      {
         this.moneyType_ = param1;
      }
      
      public function get crash() : int
      {
         return 0;
      }
      
      public function get type() : int
      {
         return CocoItem.ITEM;
      }
      
      public function get price() : int
      {
         return this.price_;
      }
      
      public function get owner() : String
      {
         return this.owner_;
      }
      
      public function get uniqueId() : Number
      {
         return this.uniqueId_;
      }
      
      public function set position(param1:int) : void
      {
         this.position_ = param1;
      }
      
      public function set expiration(param1:int) : void
      {
         this.expiration_ = param1;
      }
      
      public function clone() : IItem
      {
         var _loc1_:CocoItem = new CocoItem(this.id_,this.position_,this.quantity_,this.owner_,this.uniqueId);
         _loc1_.price_ = this.price_;
         _loc1_.moneyType_ = this.moneyType_;
         _loc1_.canTrade_ = this.canTrade_;
         _loc1_.stoneLevel_ = this.stoneLevel_;
         return _loc1_;
      }
      
      public function set owner(param1:String) : void
      {
         this.owner_ = param1;
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.id_ = param1.readInt();
         this.position_ = param1.readInt();
         this.quantity_ = param1.readUnsignedShort();
         this.price_ = param1.readInt();
         this.moneyType_ = param1.readInt();
         this.canTrade_ = param1.readInt();
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.owner_ = _loc2_.value;
         this.expiration_ = param1.readInt();
         this.uniqueId_ = param1.readDouble();
      }
      
      public function set canTrade(param1:int) : void
      {
         this.canTrade_ = param1;
      }
      
      public function get canTrade() : int
      {
         return this.canTrade_;
      }
   }
}

