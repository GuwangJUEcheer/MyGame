package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.copy.CopyPlayerInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class War3V3PanelProcessor extends AbstractProcessor
   {
      
      public function War3V3PanelProcessor()
      {
         super();
      }
      
      private function action_updateEnteringStat(param1:ByteArray) : void
      {
         var charId:int = 0;
         var stat:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            stat = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWar3V3_updateEnteringStat(charId,stat);
         }
      }
      
      public function requestWar3V3Panel_registerTeam_refuse() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.WAR_3V3_PANEL_ACTION,_loc1_);
      }
      
      public function requestWar3V3Panel_registerTeam_anouce() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.WAR_3V3_PANEL_ACTION,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_3V3_PANEL_ACTION,this.handleWar3V3PanelAction)];
      }
      
      private function action_registerResult(param1:ByteArray) : void
      {
         var stat:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            stat = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWar3V3_registerResult(stat);
         }
      }
      
      public function requestWar3V3Panel_registerTeam_conform() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.WAR_3V3_PANEL_ACTION,_loc1_);
      }
      
      private function handleWar3V3PanelAction(param1:ByteArray) : void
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
               this.action_showEnteringStats(bytes);
               break;
            case 1:
               this.action_updateEnteringStat(bytes);
               break;
            case 2:
               this.action_registerResult(bytes);
         }
      }
      
      private function action_showEnteringStats(param1:ByteArray) : void
      {
         var time:int = 0;
         var invitor:CopyPlayerInfo = null;
         var members:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var player:CopyPlayerInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            time = bytes.readInt();
            invitor = new CopyPlayerInfo();
            invitor.decode(bytes);
            members = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               player = new CopyPlayerInfo();
               player.decode(bytes);
               members.push(player);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWar3V3_showEnteringStats(time,invitor,members);
         }
      }
   }
}

