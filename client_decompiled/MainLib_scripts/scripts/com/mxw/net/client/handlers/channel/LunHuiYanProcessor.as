package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class LunHuiYanProcessor extends AbstractProcessor
   {
      
      public function LunHuiYanProcessor()
      {
         super();
      }
      
      private function action_LunHuiYanZhuFu(param1:ByteArray) : void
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
            channelListener.onLunHuiYan_updateZhuFu(zhufu);
         }
      }
      
      private function action_LunHuiYanForeignStatus(param1:ByteArray) : void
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
            channelListener.onLunHuiYan_foreignStatus(charId,stage);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.LUN_HUI_YAN,this.handleLunHuiYanAction)];
      }
      
      private function action_LunHuiYanStatus(param1:ByteArray) : void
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
            channelListener.onLunHuiYan_updateStatus(stage,count);
         }
      }
      
      private function action_LunHuiYanZhuFuStatus(param1:ByteArray) : void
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
            channelListener.onLunHuiYan_updateZhuFuStatus(itemid,delta,remaining,total);
         }
      }
      
      public function requestLunHuiYan_StageUp() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.LUN_HUI_YAN,_loc1_);
      }
      
      private function handleLunHuiYanAction(param1:ByteArray) : void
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
               this.action_LunHuiYanStatus(bytes);
               break;
            case 1:
               this.action_LunHuiYanZhuFu(bytes);
               break;
            case 2:
               this.action_LunHuiYanStageupResult(bytes);
               break;
            case 3:
               this.action_LunHuiYanForeignStatus(bytes);
               break;
            case 4:
               this.action_LunHuiYanZhuFuStatus(bytes);
               break;
            case 5:
               this.action_LunHuiYanSorbJingHun(bytes);
         }
      }
      
      private function action_LunHuiYanSorbJingHun(param1:ByteArray) : void
      {
         var from:int = 0;
         var to:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            from = bytes.readInt();
            to = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLunHuiYan_sorbJingHun(from,to);
         }
      }
      
      private function action_LunHuiYanStageupResult(param1:ByteArray) : void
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
            channelListener.onLunHuiYan_stageupResult(result,useFake);
         }
      }
   }
}

