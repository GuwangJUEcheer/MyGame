package com.mxw.data.stall
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class StallMoneyItem implements ISerializable
   {
      
      public var yuanBao:int = 0;
      
      public var isJingBi:Boolean = false;
      
      public var jingBi:int = 0;
      
      public function StallMoneyItem()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.isJingBi = param1.readBoolean();
         this.jingBi = param1.readInt();
         this.yuanBao = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

