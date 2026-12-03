package com.mxw.data.boss
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class BossEnvInfo implements ISerializable
   {
      
      public var type:int;
      
      public var mode:int;
      
      public var tagBgColor:int;
      
      public var delay:int;
      
      public var tagColor:int;
      
      public var oid:int;
      
      public var maxHP:int;
      
      public var currHP:int;
      
      public var env:String;
      
      public function BossEnvInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.mode = param1.readByte();
         if(5 == this.mode)
         {
            this.oid = param1.readInt();
            this.currHP = param1.readInt();
            this.maxHP = param1.readInt();
            this.tagColor = param1.readByte();
            this.tagBgColor = param1.readByte();
         }
         else if(1 == this.mode)
         {
            this.type = param1.readByte();
            this.delay = param1.readInt();
         }
         else
         {
            this.env = param1.readUTF();
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

