package com.mxw.data.pk
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class PkHero implements ISerializable
   {
      
      public var trend:int = 0;
      
      public var pkLevel:int = 0;
      
      public var name:String = null;
      
      public var charLevel:int = 0;
      
      public var charId:int = 0;
      
      public function PkHero()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.pkLevel = param1.readInt();
         this.charId = param1.readInt();
         this.charLevel = param1.readInt();
         this.name = param1.readUTF();
         this.trend = param1.readByte();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.pkLevel);
         param1.writeInt(this.charId);
         param1.writeInt(this.charLevel);
         if(this.name == null)
         {
            param1.writeUTF("");
         }
         else
         {
            param1.writeUTF(this.name);
         }
         param1.writeByte(this.trend);
      }
   }
}

