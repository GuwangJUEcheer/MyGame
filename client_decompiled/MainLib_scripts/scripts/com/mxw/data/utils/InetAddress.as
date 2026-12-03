package com.mxw.data.utils
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class InetAddress implements ISerializable
   {
      
      public var port:int;
      
      public var ip:String;
      
      public function InetAddress()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:ByteArray = new ByteArray();
         param1.readBytes(_loc2_,0,4);
         this.ip = (_loc2_[0] & 0xFF) + "." + (_loc2_[1] & 0xFF) + "." + (_loc2_[2] & 0xFF) + "." + (_loc2_[3] & 0xFF);
         this.port = param1.readUnsignedShort();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

