package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class War3V3SomeoneLeaveMatchingProcessor extends AbstractProcessor
   {
      
      public function War3V3SomeoneLeaveMatchingProcessor()
      {
         super();
      }
      
      private function handleWarPanelAction(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onWar3V3_SomeoneLeaveMatching(0);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_3V3_SOMEONE_LEAVE_MATCHING,this.handleWarPanelAction)];
      }
   }
}

