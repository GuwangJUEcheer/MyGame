package com.mxw.data.exchange
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.ItemPair;
   import flash.utils.ByteArray;
   
   public class ExchangeItem implements ISerializable
   {
      
      public var restTime:int;
      
      public var isTimeLimited:Boolean;
      
      public var needJinBi:int;
      
      public var needItems:Array = null;
      
      public var totalCountLimit:int;
      
      public var needYuanBao:int;
      
      public var singleCountLimit:int;
      
      public var sn:int;
      
      public var needLiJin:int;
      
      public var targetItemid:int;
      
      public var exchangeCount:int;
      
      public var targetBind:Boolean;
      
      public var singleExchanged:int;
      
      public var targetQuantity:int;
      
      public function ExchangeItem()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:ItemPair = null;
         this.sn = param1.readInt();
         this.isTimeLimited = param1.readByte() == 1;
         this.restTime = param1.readInt();
         this.totalCountLimit = param1.readInt();
         this.singleCountLimit = param1.readInt();
         this.exchangeCount = param1.readInt();
         this.singleExchanged = param1.readInt();
         this.targetItemid = param1.readInt();
         this.targetQuantity = param1.readInt();
         this.targetBind = param1.readByte() == 1;
         this.needJinBi = param1.readInt();
         this.needLiJin = param1.readInt();
         this.needYuanBao = param1.readInt();
         this.needItems = new Array();
         var _loc2_:int = param1.readInt();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new ItemPair();
            _loc4_.itemid = param1.readInt();
            _loc4_.count = param1.readInt();
            this.needItems.push(_loc4_);
            _loc3_++;
         }
      }
   }
}

