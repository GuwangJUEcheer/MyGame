package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.war.War3V3EndStatics;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class War3V3StaticsEndWarProcessor extends AbstractProcessor
   {
      
      public function War3V3StaticsEndWarProcessor()
      {
         super();
      }
      
      public function requestLeaveWar3V3() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         sendPacket(SendOpCodes.WAR_3V3_LEAVE,_loc1_);
      }
      
      private function handleWarPanelAction(param1:ByteArray) : void
      {
         var war3V3EndStatics:War3V3EndStatics = null;
         var bytes:ByteArray = param1;
         try
         {
            war3V3EndStatics = new War3V3EndStatics();
            war3V3EndStatics.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWar3V3_statics_end(war3V3EndStatics);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_3V3_STATICS_END,this.handleWarPanelAction)];
      }
   }
}

