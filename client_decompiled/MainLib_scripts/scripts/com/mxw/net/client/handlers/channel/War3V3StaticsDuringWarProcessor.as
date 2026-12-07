package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.war.War3V3Statics;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class War3V3StaticsDuringWarProcessor extends AbstractProcessor
   {
      
      public function War3V3StaticsDuringWarProcessor()
      {
         super();
      }
      
      private function handleWarPanelAction(param1:ByteArray) : void
      {
         var war3V3Statics:War3V3Statics = null;
         var bytes:ByteArray = param1;
         try
         {
            war3V3Statics = new War3V3Statics();
            war3V3Statics.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWar3V3_statics_during(war3V3Statics);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_3V3_STATICS_DURING,this.handleWarPanelAction)];
      }
   }
}

