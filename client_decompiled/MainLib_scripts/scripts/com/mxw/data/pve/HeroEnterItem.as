package com.mxw.data.pve
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class HeroEnterItem implements ISerializable
   {
      
      public var copyId:int = 0;
      
      public var enterCnt:int = 0;
      
      public function HeroEnterItem()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.copyId);
         param1.writeInt(this.enterCnt);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.copyId = param1.readInt();
         this.enterCnt = param1.readInt();
      }
   }
}

