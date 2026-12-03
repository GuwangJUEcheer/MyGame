package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class FlyNoticeProcessor extends AbstractProcessor
   {
      
      public function FlyNoticeProcessor()
      {
         super();
      }
      
      private function handleFlyNotice(param1:ByteArray) : void
      {
         var type:int = 0;
         var remainSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            type = bytes.readInt();
            remainSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onFlyNotice(type,remainSec);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.FLY_NOTICE,this.handleFlyNotice)];
      }
   }
}

