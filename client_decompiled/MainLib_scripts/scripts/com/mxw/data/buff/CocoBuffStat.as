package com.mxw.data.buff
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CocoBuffStat implements ISerializable
   {
      
      public var type:int;
      
      public var skillId:int;
      
      public var value:Number;
      
      public var skillLevel:int;
      
      public var duration:int;
      
      public function CocoBuffStat()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.type = param1.readUnsignedByte();
         this.value = param1.readDouble();
         this.skillId = param1.readInt();
         this.skillLevel = param1.readInt();
         this.duration = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

