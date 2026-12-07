package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class War3V3StartInfoProcessor extends AbstractProcessor
   {
      
      public function War3V3StartInfoProcessor()
      {
         super();
      }
      
      private function handleWarPanelAction(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.onWar3V3_StartInfo(_loc2_);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_3V3_START_INFO,this.handleWarPanelAction)];
      }
   }
}

