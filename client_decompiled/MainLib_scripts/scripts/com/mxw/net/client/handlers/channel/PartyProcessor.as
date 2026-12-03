package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.party.PartyCharacter;
   import com.mxw.data.party.PartyMemberStats;
   import com.mxw.data.party.PartyStatus;
   import com.mxw.data.utils.ArrayCodec;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.net.utils.ObjectUtil;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public final class PartyProcessor extends AbstractProcessor
   {
      
      private var logger_:ILogger = Log.getLogger("PartyProcessor");
      
      public function PartyProcessor()
      {
         super();
      }
      
      private function handleAction_DENY_APPLICATION(param1:ByteArray) : void
      {
         var partyMember:PartyCharacter = null;
         var bytes:ByteArray = param1;
         try
         {
            partyMember = new PartyCharacter();
            partyMember.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onDenyPartyApplication(partyMember);
         }
      }
      
      private function handleAction_PARTY_INVITE(param1:ByteArray) : void
      {
         var partyId:int = 0;
         var fromCharName:String = null;
         var bytes:ByteArray = param1;
         try
         {
            partyId = bytes.readInt();
            fromCharName = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyInvite(partyId,fromCharName);
         }
      }
      
      private function handleAction_PARTY_APPLICATION(param1:ByteArray) : void
      {
         var partyMember:PartyCharacter = null;
         var bytes:ByteArray = param1;
         try
         {
            partyMember = new PartyCharacter();
            partyMember.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyApplication(partyMember);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.UPDATE_PARTYMEMBER_STATS,this.handleUpdatePartyMemberStatsPacket),new RegisterInfo(ReceiveOpCodes.PARTY_OPERATION,this.handlePartyOperationPacket)];
      }
      
      public function requestChangeLeader(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getChangeLeaderRequestPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
      
      private function handleAction_PARTY_FULL(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onPartyFull();
         }
      }
      
      public function requestQueryPartyInMap() : void
      {
         var _loc1_:ByteArray = PacketCreator.getQueryPartyOnMapRequestPacket();
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc1_);
      }
      
      private function handleAction_NO_SUCH_PARTY(param1:ByteArray) : void
      {
         var partyId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            partyId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyNotExist(partyId);
         }
      }
      
      protected function handleUpdatePartyMemberStatsPacket(param1:ByteArray) : void
      {
         var memberStats:PartyMemberStats = null;
         var bytes:ByteArray = param1;
         try
         {
            memberStats = new PartyMemberStats();
            memberStats.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onUpdatePartyMemberStats(memberStats);
         }
      }
      
      protected function handlePartyOperationPacket(param1:ByteArray) : void
      {
         var mode:int = 0;
         var bytes:ByteArray = param1;
         var PARTY_CREATED:int = 8;
         var PARTY_INVITE:int = 4;
         var ALREADY_IN_A_PARTY:int = 16;
         var PARTY_FULL:int = 17;
         var NOT_FIND_CHAR:int = 18;
         var UPDATE_PARTY_NAME:int = 19;
         var DENY_REQUEST:int = 23;
         var UPDATE_PARTY_DISBAND:int = 12;
         var UPDATE_PARTY_EXPEL:int = 13;
         var UPDATE_PARTY_LEAVE:int = 14;
         var UPDATE_PARTY_JOIN:int = 15;
         var UPDATE_PARTY_SILENT_UPDATE_LOG_ONOFF:int = 7;
         var UPDATE_PARTY_CHANGE_LEADER:int = 26;
         var SHOW_PARTY_INFO:int = 27;
         var PARTY_PORTAL:int = 35;
         var SHOW_PARTIES_ON_MAP:int = 36;
         var DENY_APPLICATION:int = 37;
         var PARTY_APPLICATION:int = 38;
         var NO_SUCH_PARTY:int = 39;
         try
         {
            mode = int(bytes.readUnsignedByte());
            this.logger_.debug("handlePartyOperationPacket mode = 0x{0}",mode.toString(16));
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(mode)
         {
            case PARTY_CREATED:
               this.handleAction_PARTY_CREATE(bytes);
               break;
            case PARTY_INVITE:
               this.handleAction_PARTY_INVITE(bytes);
               break;
            case ALREADY_IN_A_PARTY:
               this.handleAction_ALREADY_IN_A_PARTY(bytes);
               break;
            case PARTY_FULL:
               this.handleAction_PARTY_FULL(bytes);
               break;
            case NOT_FIND_CHAR:
               this.handleAction_NOT_FIND_CHAR(bytes);
               break;
            case DENY_REQUEST:
               this.handleAction_DENY_REQUEST(bytes);
               break;
            case UPDATE_PARTY_DISBAND:
               this.handleAction_UPDATE_PARTY_DISBAND(bytes);
               break;
            case UPDATE_PARTY_EXPEL:
               this.handleAction_UPDATE_PARTY_EXPEL(bytes);
               break;
            case UPDATE_PARTY_LEAVE:
               this.handleAction_UPDATE_PARTY_LEAVE(bytes);
               break;
            case UPDATE_PARTY_JOIN:
               this.handleAction_UPDATE_PARTY_JOIN(bytes);
               break;
            case UPDATE_PARTY_SILENT_UPDATE_LOG_ONOFF:
               this.handleAction_UPDATE_PARTY_SILENT_UPDATE_LOG_ONOFF(bytes);
               break;
            case UPDATE_PARTY_CHANGE_LEADER:
               this.handleAction_UPDATE_PARTY_CHANGE_LEADER(bytes);
               break;
            case PARTY_PORTAL:
               this.handleAction_PARTY_PORTAL(bytes);
               break;
            case UPDATE_PARTY_NAME:
               this.handleAction_UPDATE_PARTY_NAME(bytes);
               break;
            case SHOW_PARTY_INFO:
               this.handleAction_SHOW_PARTY_INFO(bytes);
               break;
            case SHOW_PARTIES_ON_MAP:
               this.handleAction_SHOW_PARTIES_ON_MAP(bytes);
               break;
            case DENY_APPLICATION:
               this.handleAction_DENY_APPLICATION(bytes);
               break;
            case PARTY_APPLICATION:
               this.handleAction_PARTY_APPLICATION(bytes);
               break;
            case NO_SUCH_PARTY:
               this.handleAction_NO_SUCH_PARTY(bytes);
               break;
            default:
               reportDecodingError(new Error("invalid party operation " + mode));
         }
      }
      
      public function requestDisbandParty() : void
      {
         var _loc1_:ByteArray = PacketCreator.getDisbandPartyRequestPacket();
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc1_);
      }
      
      private function handleAction_UPDATE_PARTY_DISBAND(param1:ByteArray) : void
      {
         var targetId:int = 0;
         var partyId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            targetId = bytes.readInt();
            partyId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyDisband(partyId,targetId);
         }
      }
      
      private function handleAction_NOT_FIND_CHAR(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onNotFindChar();
         }
      }
      
      private function handleAction_SHOW_PARTY_INFO(param1:ByteArray) : void
      {
         var partyStatus:PartyStatus = null;
         var bytes:ByteArray = param1;
         try
         {
            partyStatus = new PartyStatus();
            partyStatus.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowPartyInfo(partyStatus);
         }
      }
      
      private function handleAction_UPDATE_PARTY_LEAVE(param1:ByteArray) : void
      {
         var targetId:int = 0;
         var targetName:String = null;
         var partyStatus:PartyStatus = null;
         var bytes:ByteArray = param1;
         try
         {
            targetId = bytes.readInt();
            targetName = bytes.readUTF();
            partyStatus = new PartyStatus();
            partyStatus.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyLeave(targetId,targetName,partyStatus);
         }
      }
      
      private function handleAction_UPDATE_PARTY_NAME(param1:ByteArray) : void
      {
         var partyId:int = 0;
         var partyName:String = null;
         var bytes:ByteArray = param1;
         try
         {
            partyId = bytes.readInt();
            partyName = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdatePartyName(partyId,partyName);
         }
      }
      
      private function handleAction_UPDATE_PARTY_JOIN(param1:ByteArray) : void
      {
         var targetName:String = null;
         var partyStatus:PartyStatus = null;
         var bytes:ByteArray = param1;
         try
         {
            targetName = bytes.readUTF();
            partyStatus = new PartyStatus();
            partyStatus.decode(bytes);
            this.logger_.debug("party join: {0}",ObjectUtil.toString(partyStatus));
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyJoin(targetName,partyStatus);
         }
      }
      
      private function handleAction_UPDATE_PARTY_SILENT_UPDATE_LOG_ONOFF(param1:ByteArray) : void
      {
         var partyStatus:PartyStatus = null;
         var bytes:ByteArray = param1;
         try
         {
            partyStatus = new PartyStatus();
            partyStatus.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartySilentUpdateLogOnOff(partyStatus);
         }
      }
      
      private function handleAction_DENY_REQUEST(param1:ByteArray) : void
      {
         var charName:String = null;
         var bytes:ByteArray = param1;
         try
         {
            charName = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onDenyRequest(charName);
         }
      }
      
      public function requestLeaveParty() : void
      {
         var _loc1_:ByteArray = PacketCreator.getLeavePartyRequestPacket();
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc1_);
      }
      
      public function requestQueryParyInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getQueryPartyInfoRequestPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
      
      public function requestAcceptPartyApplication(param1:int, param2:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getAcceptApplicationRequestPacket(param1,param2);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc3_);
      }
      
      public function requestDenyPartyInvitation(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getDenyPartyInvitationRequestPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
      
      public function requestDenyPartyApplication(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getDenyPartyApplicationRequestPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
      
      private function handleAction_PARTY_PORTAL(param1:ByteArray) : void
      {
         var townId:int = 0;
         var targetId:int = 0;
         var position:Point = null;
         var bytes:ByteArray = param1;
         try
         {
            townId = bytes.readInt();
            targetId = bytes.readInt();
            position = new Point();
            position.x = bytes.readInt();
            position.y = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyPortal(townId,targetId,position);
         }
      }
      
      private function handleAction_SHOW_PARTIES_ON_MAP(param1:ByteArray) : void
      {
         var codec:ArrayCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            codec = new ArrayCodec(PartyStatus);
            codec.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowPartiesOnMap(codec.value);
         }
      }
      
      private function handleAction_UPDATE_PARTY_CHANGE_LEADER(param1:ByteArray) : void
      {
         var partyId:int = 0;
         var targetId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            partyId = bytes.readInt();
            targetId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyChangeLeader(partyId,targetId);
         }
      }
      
      private function handleAction_UPDATE_PARTY_EXPEL(param1:ByteArray) : void
      {
         var targetId:int = 0;
         var targetName:String = null;
         var partyStatus:PartyStatus = null;
         var bytes:ByteArray = param1;
         try
         {
            targetId = bytes.readInt();
            targetName = bytes.readUTF();
            partyStatus = new PartyStatus();
            partyStatus.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPartyExpel(targetId,targetName,partyStatus);
         }
      }
      
      public function requestAcceptInvitation(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getAcceptInvitationRequestPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
      
      public function requestExpel(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getExpelRequestPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
      
      private function handleAction_PARTY_CREATE(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onPartyCreated();
         }
      }
      
      public function requestInvite(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getInviteRequestPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
      
      public function requestUpdatePartyName(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getUpdatePartyNameRequestPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
      
      public function requestCreateParty() : void
      {
         var _loc1_:ByteArray = PacketCreator.getCreatePartyRequestPacket();
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc1_);
      }
      
      private function handleAction_ALREADY_IN_A_PARTY(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onAlreadyInAParty();
         }
      }
      
      public function requestPartyMemberApplication(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getPartyMemberApplicationPacket(param1);
         sendPacket(SendOpCodes.PARTY_OPERATION,_loc2_);
      }
   }
}

