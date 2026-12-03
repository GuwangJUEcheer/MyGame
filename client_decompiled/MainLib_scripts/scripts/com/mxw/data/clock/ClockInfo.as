package com.mxw.data.clock
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ClockInfo implements ISerializable
   {
      
      public var hour:int;
      
      public var sec:int;
      
      public var min:int;
      
      public var clock_type:int;
      
      public var time_to_live:int;
      
      public function ClockInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.clock_type = param1.readByte();
         if(this.clock_type == 2)
         {
            this.time_to_live = param1.readInt();
         }
         else if(this.clock_type == 1)
         {
            this.hour = param1.readByte();
            this.min = param1.readByte();
            this.sec = param1.readByte();
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("ClockInfo::encode not implemented");
      }
   }
}

