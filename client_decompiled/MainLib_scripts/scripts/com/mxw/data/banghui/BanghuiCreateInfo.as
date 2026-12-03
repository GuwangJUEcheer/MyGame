package com.mxw.data.banghui
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class BanghuiCreateInfo implements ISerializable
   {
      
      public var flagStyle:int;
      
      public var name:String;
      
      public var flagName:String;
      
      public var notice:String;
      
      public var flagColor:int;
      
      public function BanghuiCreateInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeUTF(this.name);
         param1.writeUTF(this.notice);
         param1.writeUTF(this.flagName);
         param1.writeInt(this.flagStyle);
         param1.writeInt(this.flagColor);
      }
      
      public function decode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

