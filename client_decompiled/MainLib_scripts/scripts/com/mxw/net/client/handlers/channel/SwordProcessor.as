package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class SwordProcessor extends AbstractProcessor
   {
      
      public function SwordProcessor()
      {
         super();
      }
      
      private function action_SwordForeignStatus(param1:ByteArray) : void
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
            channelListener.onSword_foreignStatus(charId,stage);
         }
      }
      
      private function action_SwordZhuFu(param1:ByteArray) : void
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
            channelListener.onSword_updateZhuFu(zhufu);
         }
      }
      
      private function action_SwordStatus(param1:ByteArray) : void
      {
         var stage:int = 0;
         var zhufu:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            stage = bytes.readInt();
            zhufu = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSword_updateStatus(stage,zhufu);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.SWORD_ACTION,this.handleSwordAction)];
      }
      
      public function requestSword_StageUp() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.SWORD_ACTION,_loc1_);
      }
      
      private function action_SwordStageupResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSword_stageupResult(result);
         }
      }
      
      private function handleSwordAction(param1:ByteArray) : void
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
               this.action_SwordStatus(bytes);
               break;
            case 1:
               this.action_SwordZhuFu(bytes);
               break;
            case 2:
               this.action_SwordStageupResult(bytes);
               break;
            case 3:
               this.action_SwordForeignStatus(bytes);
         }
      }
      
      public function requestSword_Info() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.SWORD_ACTION,_loc1_);
      }
   }
}

