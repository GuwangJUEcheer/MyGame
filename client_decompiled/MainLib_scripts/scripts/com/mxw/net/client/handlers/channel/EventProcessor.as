package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.event.EventStatus;
   import com.mxw.data.utils.ArrayCodec;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class EventProcessor extends AbstractProcessor
   {
      
      private var logger_:ILogger = Log.getLogger("EventProcessor");
      
      public function EventProcessor()
      {
         super();
      }
      
      public function requestCompleteEventLoop(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEventLoopActionPacket(2,param1,param2);
         sendPacket(SendOpCodes.EVENT_ACTION,_loc3_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.EVENT_LIST,this.handleEventListPacket),new RegisterInfo(ReceiveOpCodes.EVENT_STATUS,this.handleEventStatusPacket)];
      }
      
      public function handleEventListPacket(param1:ByteArray) : void
      {
         var codec:ArrayCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            codec = new ArrayCodec(EventStatus);
            codec.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onEventStatusList(codec.value);
         }
      }
      
      public function requestForfeitEventLoop(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEventLoopActionPacket(3,param1,param2);
         sendPacket(SendOpCodes.EVENT_ACTION,_loc3_);
      }
      
      public function requestStartEventLoop(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEventLoopActionPacket(1,param1,param2);
         sendPacket(SendOpCodes.EVENT_ACTION,_loc3_);
      }
      
      public function handleEventStatusPacket(param1:ByteArray) : void
      {
         var status:EventStatus = null;
         var bytes:ByteArray = param1;
         try
         {
            status = new EventStatus();
            status.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onEventStatus(status);
         }
      }
   }
}

