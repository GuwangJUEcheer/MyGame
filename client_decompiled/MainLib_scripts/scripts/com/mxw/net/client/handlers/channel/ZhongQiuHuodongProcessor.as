package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class ZhongQiuHuodongProcessor extends AbstractProcessor
   {
      
      public function ZhongQiuHuodongProcessor()
      {
         super();
      }
      
      private function handleZhongQiuHuodongAction(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cmd = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 0:
               this.action_showZhongQiuHuodongCountDown(bytes);
               break;
            case 1:
               this.action_zhongQiuHuodongGetPrizeResult(bytes);
         }
      }
      
      private function action_zhongQiuHuodongGetPrizeResult(param1:ByteArray) : void
      {
         var success:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            success = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onZhongQiuHuodongGetPrizeResult(success);
         }
      }
      
      public function requestGetLiBao() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.ZHONGQIU_HUODONG,_loc1_);
      }
      
      private function action_showZhongQiuHuodongCountDown(param1:ByteArray) : void
      {
         var remainSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            remainSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onZhongQiuHuodong(remainSec);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.ZHONGQIU_HUODONG,this.handleZhongQiuHuodongAction)];
      }
   }
}

