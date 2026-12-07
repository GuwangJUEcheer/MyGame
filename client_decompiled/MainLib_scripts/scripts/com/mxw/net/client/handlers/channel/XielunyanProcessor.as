package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class XielunyanProcessor extends AbstractProcessor
   {
      
      public function XielunyanProcessor()
      {
         super();
      }
      
      public function requestXieLunYan_StageUp() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.XIELUNYAN_ACTION,_loc1_);
      }
      
      private function action_XieLunYanStageupResult(param1:ByteArray) : void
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
            channelListener.onXieLunYan_stageupResult(result,useFake);
         }
      }
      
      private function handleXieLunYanAction(param1:ByteArray) : void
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
               this.action_XieLunYanStatus(bytes);
               break;
            case 1:
               this.action_XieLunYanZhuFu(bytes);
               break;
            case 2:
               this.action_XieLunYanStageupResult(bytes);
               break;
            case 3:
               this.action_XieLunYanForeignStatus(bytes);
               break;
            case 4:
               this.action_XieLunYanZhuFuStatus(bytes);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.XIELUNYAN_ACTION,this.handleXieLunYanAction)];
      }
      
      private function action_XieLunYanForeignStatus(param1:ByteArray) : void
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
            channelListener.onXieLunYan_foreignStatus(charId,stage);
         }
      }
      
      private function action_XieLunYanZhuFu(param1:ByteArray) : void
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
            channelListener.onXieLunYan_updateZhuFu(zhufu);
         }
      }
      
      private function action_XieLunYanZhuFuStatus(param1:ByteArray) : void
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
            channelListener.onXieLunYan_updateZhuFuStatus(itemid,delta,remaining,total);
         }
      }
      
      private function action_XieLunYanStatus(param1:ByteArray) : void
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
            channelListener.onXieLunYan_updateStatus(stage,count);
         }
      }
   }
}

