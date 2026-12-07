package com.mxw.data.paihang
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class PaiHangInfo implements ISerializable
   {
      
      public var petUid:Number = 0;
      
      public var name:String = null;
      
      public var value:Number = 0;
      
      public var charId:int = 0;
      
      public var serverId:int = 0;
      
      public function PaiHangInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.serverId = param1.readInt();
         this.charId = param1.readInt();
         this.name = param1.readUTF();
         this.petUid = param1.readDouble();
         this.value = param1.readDouble();
      }
   }
}

