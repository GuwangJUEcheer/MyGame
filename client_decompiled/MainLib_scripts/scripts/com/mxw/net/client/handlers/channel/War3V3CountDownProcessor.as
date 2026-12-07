package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class War3V3CountDownProcessor extends AbstractProcessor
   {
      
      public function War3V3CountDownProcessor()
      {
         super();
      }
      
      private function handleWarPanelAction(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         var _loc3_:int = param1.readInt();
         if(channelListener)
         {
            channelListener.onWar3V3_CountDown(_loc2_,_loc3_);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_3V3_COUNT_DOWN,this.handleWarPanelAction)];
      }
   }
}

