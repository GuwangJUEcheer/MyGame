package com.mxw.data.event
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class EventStatus implements ISerializable
   {
      
      public var eventOpen:Boolean;
      
      public var loopSize:int;
      
      public var loopData:LoopData;
      
      public var endTime:String;
      
      public var eventId:int;
      
      public var startTime:String;
      
      public var eventStatus:int;
      
      public var date:String;
      
      public var loopStatus:int;
      
      public var currentLoopId:int;
      
      public function EventStatus()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.eventId = param1.readInt();
         this.eventStatus = param1.readByte();
         this.eventOpen = param1.readBoolean();
         this.date = param1.readUTF();
         this.startTime = param1.readUTF();
         this.endTime = param1.readUTF();
         this.loopSize = param1.readShort();
         this.currentLoopId = param1.readInt();
         this.loopStatus = param1.readByte();
         this.loopData = new LoopData();
         this.loopData.decode(param1);
      }
   }
}

