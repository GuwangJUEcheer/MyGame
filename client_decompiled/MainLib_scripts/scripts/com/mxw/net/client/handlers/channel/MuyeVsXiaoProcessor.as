package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class MuyeVsXiaoProcessor extends AbstractProcessor
   {
      
      public function MuyeVsXiaoProcessor()
      {
         super();
      }
      
      private function action_showJinShuState(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         var _loc3_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.on_showJinShuState(_loc2_,_loc3_);
         }
      }
      
      private function action_cancelJinShuState(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.on_cancelJinShuState(_loc2_);
         }
      }
      
      public function request_getGain() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.MUYE_VS_XIAO,_loc1_);
      }
      
      private function action_prizeResult(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.on_muyevsxiao_prizeResult(_loc2_);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.MUYE_VS_XIAO,this.handleMuyeVsXiaoAction)];
      }
      
      private function action_countDown(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.on_muyevsxiao_countdown(_loc2_);
         }
      }
      
      private function action_prizePopup(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         var _loc3_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.on_muyevsxiao_prizePopup(_loc2_,_loc3_);
         }
      }
      
      private function action_updateJinShuState(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         var _loc3_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.on_updateJinShuState(_loc2_,_loc3_);
         }
      }
      
      private function handleMuyeVsXiaoAction(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 0:
               this.action_updateJinShuState(bytes);
               break;
            case 1:
               this.action_showJinShuState(bytes);
               break;
            case 2:
               this.action_cancelJinShuState(bytes);
               break;
            case 3:
               this.action_prizePopup(bytes);
               break;
            case 4:
               this.action_prizeResult(bytes);
               break;
            case 5:
               this.action_countDown(bytes);
               break;
            case 6:
               this.action_warfieldStat(bytes);
         }
      }
      
      private function action_warfieldStat(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.on_muyevsxiao_warfieldStat(_loc2_);
         }
      }
   }
}

