package com.mxw.data.chengjiu
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ChengJiuSearchItem implements ISerializable
   {
      
      public var value:int = 0;
      
      public var index:int = 0;
      
      public function ChengJiuSearchItem()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.index = param1.readInt();
         this.value = param1.readInt();
      }
   }
}

