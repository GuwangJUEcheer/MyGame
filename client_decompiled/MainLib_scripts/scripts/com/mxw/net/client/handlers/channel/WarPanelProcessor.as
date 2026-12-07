package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.war.WarChampionInfo;
   import com.mxw.data.war.WarChannelInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class WarPanelProcessor extends AbstractProcessor
   {
      
      public function WarPanelProcessor()
      {
         super();
      }
      
      public function requestWarPanel_action_gainChampionAward() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(6);
         sendPacket(SendOpCodes.WAR_PANEL_ACTION,_loc1_);
      }
      
      public function requestWarPanel_selectWarServer(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.WAR_PANEL_ACTION,_loc2_);
      }
      
      private function action_updateAreaExpRate(param1:ByteArray) : void
      {
         var expRate:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            expRate = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarPanel_updateAreaExpRate(expRate);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_PANEL_ACTION,this.handleWarPanelAction)];
      }
      
      public function requestWarPanel_championInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(5);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.WAR_PANEL_ACTION,_loc2_);
      }
      
      private function action_updateBangShenQi(param1:ByteArray) : void
      {
         var shenqiId:int = 0;
         var owner:String = null;
         var bytes:ByteArray = param1;
         try
         {
            shenqiId = bytes.readInt();
            owner = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarPanel_updateBangShenQi(shenqiId,owner);
         }
      }
      
      public function requestWarPanel_gainAll() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         sendPacket(SendOpCodes.WAR_PANEL_ACTION,_loc1_);
      }
      
      public function requestWarPanel_gain3v3Award() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(7);
         sendPacket(SendOpCodes.WAR_PANEL_ACTION,_loc1_);
      }
      
      private function action_updateExpRateInWar(param1:ByteArray) : void
      {
         var exp_rate:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            exp_rate = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarPanel_updateExpRateInWar(exp_rate);
         }
      }
      
      public function requestWarPanel_warServerList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.WAR_PANEL_ACTION,_loc1_);
      }
      
      public function requestWarPanel_getGainInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.WAR_PANEL_ACTION,_loc1_);
      }
      
      private function action_warServerList(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var list:Array = null;
         var i:int = 0;
         var maxLoad:int = 0;
         var chnInfo:WarChannelInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            cnt = bytes.readInt();
            list = new Array();
            i = 0;
            while(i < cnt)
            {
               chnInfo = new WarChannelInfo();
               chnInfo.decode(bytes);
               list.push(chnInfo);
               i++;
            }
            maxLoad = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarPanel_warServerInfo(list,maxLoad);
         }
      }
      
      private function action_updateChampionList(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var list:Array = null;
         var i:int = 0;
         var chm:WarChampionInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            cnt = bytes.readInt();
            list = new Array();
            i = 0;
            while(i < cnt)
            {
               chm = new WarChampionInfo();
               chm.decode(bytes);
               list.push(chm);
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
            channelListener.onWarPanel_updateWarChampionList(list);
         }
      }
      
      private function handleWarPanelAction(param1:ByteArray) : void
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
               this.action_warServerList(bytes);
               break;
            case 1:
               this.action_updateGainInfo(bytes);
               break;
            case 2:
               this.action_updateExpRateInWar(bytes);
               break;
            case 3:
               this.action_updateChampionList(bytes);
               break;
            case 4:
               this.action_championFullInfo(bytes);
               break;
            case 5:
               this.action_updateAreaExpRate(bytes);
               break;
            case 6:
               this.action_updateBangShenQi(bytes);
         }
      }
      
      public function requestWarPanel_searchChapions() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.WAR_PANEL_ACTION,_loc1_);
      }
      
      private function action_championFullInfo(param1:ByteArray) : void
      {
         var charFullInfo:CharacterFullInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            charFullInfo = new CharacterFullInfo();
            charFullInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarPanel_championFullInfo(charFullInfo);
         }
      }
      
      private function action_updateGainInfo(param1:ByteArray) : void
      {
         var exp:int = 0;
         var frame:int = 0;
         var meso:int = 0;
         var zq:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            exp = bytes.readInt();
            frame = bytes.readInt();
            meso = bytes.readInt();
            zq = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarPanel_updateGainInfo(exp,frame,meso,zq);
         }
      }
   }
}

