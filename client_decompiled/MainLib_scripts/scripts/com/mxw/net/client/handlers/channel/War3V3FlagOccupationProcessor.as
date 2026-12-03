package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class War3V3FlagOccupationProcessor extends AbstractProcessor
   {
      
      public function War3V3FlagOccupationProcessor()
      {
         super();
      }
      
      public function sendFlagOccupationMessage(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.WAR_3V3_FLAG_OCCUPATION,_loc2_);
      }
      
      private function handleWarPanelAction(param1:ByteArray) : void
      {
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_3V3_FLAG_OCCUPATION,this.handleWarPanelAction)];
      }
   }
}

