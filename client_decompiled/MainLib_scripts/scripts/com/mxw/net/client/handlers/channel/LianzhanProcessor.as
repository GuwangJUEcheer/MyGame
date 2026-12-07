package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class LianzhanProcessor extends AbstractProcessor
   {
      
      public function LianzhanProcessor()
      {
         super();
      }
      
      private function actionLianzhanStage(param1:ByteArray) : void
      {
         var stage:int = 0;
         var expRate:int = 0;
         var remainSec:int = 0;
         var totalSec:int = 0;
         var chrId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            stage = bytes.readShort();
            expRate = bytes.readShort();
            remainSec = bytes.readInt();
            totalSec = bytes.readInt();
            chrId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLianzhanStage(stage,expRate,remainSec,totalSec,chrId);
         }
      }
      
      private function actionLianzhanCount(param1:ByteArray) : void
      {
         var count:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            count = bytes.readShort();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLianzhanCount(count);
         }
      }
      
      private function handleLianzhanPacket(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 1:
               this.actionLianzhanCount(bytes);
               break;
            case 2:
               this.actionLianzhanStage(bytes);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.LIANZHAN,this.handleLianzhanPacket)];
      }
   }
}

