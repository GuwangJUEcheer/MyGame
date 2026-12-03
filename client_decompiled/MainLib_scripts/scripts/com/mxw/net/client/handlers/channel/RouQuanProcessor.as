package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class RouQuanProcessor extends AbstractProcessor
   {
      
      public function RouQuanProcessor()
      {
         super();
      }
      
      private function action_RouQuanStatus(param1:ByteArray) : void
      {
         var stage:int = 0;
         var count:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            stage = bytes.readInt();
            count = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRouQuan_updateStatus(stage,count);
         }
      }
      
      public function requestRouQuan_StageUp() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.ROU_QUAN,_loc1_);
      }
      
      private function action_RouQuanForeignStatus(param1:ByteArray) : void
      {
         var charId:int = 0;
         var stage:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            stage = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRouQuan_foreignStatus(charId,stage);
         }
      }
      
      private function action_RouQuanZhuFu(param1:ByteArray) : void
      {
         var zhufu:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            zhufu = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRouQuan_updateZhuFu(zhufu);
         }
      }
      
      private function handleRouQuanAction(param1:ByteArray) : void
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
               this.action_RouQuanStatus(bytes);
               break;
            case 1:
               this.action_RouQuanZhuFu(bytes);
               break;
            case 2:
               this.action_RouQuanStageupResult(bytes);
               break;
            case 3:
               this.action_RouQuanForeignStatus(bytes);
               break;
            case 4:
               this.action_RouQuanZhuFuStatus(bytes);
         }
      }
      
      private function action_RouQuanZhuFuStatus(param1:ByteArray) : void
      {
         var itemid:int = 0;
         var delta:int = 0;
         var remaining:int = 0;
         var total:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            itemid = bytes.readInt();
            delta = bytes.readInt();
            remaining = bytes.readInt();
            total = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRouQuan_updateZhuFuStatus(itemid,delta,remaining,total);
         }
      }
      
      private function action_RouQuanStageupResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var useFake:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
            useFake = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRouQuan_stageupResult(result,useFake);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.ROU_QUAN,this.handleRouQuanAction)];
      }
   }
}

