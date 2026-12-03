package com.mxw.data.chengjiu
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ChengJiuGainedItem implements ISerializable
   {
      
      public var tabid:int = 0;
      
      public var index:int = 0;
      
      public function ChengJiuGainedItem()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.tabid = param1.readInt();
         this.index = param1.readInt();
      }
   }
}

