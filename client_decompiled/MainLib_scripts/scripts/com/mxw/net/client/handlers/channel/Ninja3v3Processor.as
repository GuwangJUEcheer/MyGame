package com.mxw.net.client.handlers.channel
{
   import com.mxw.common.API;
   import com.mxw.data.war.WarFlag;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   import flash.utils.getDefinitionByName;
   
   public class Ninja3v3Processor extends AbstractProcessor
   {
      
      public function Ninja3v3Processor()
      {
         super();
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.NINJA_3V3_ACTION,this.handleAction)];
      }
      
      public function requestSnapshot() : void
      {
         sendAction(0);
      }
      
      public function requestStartMatching() : void
      {
         sendAction(1);
      }
      
      public function requestCancelMatching() : void
      {
         sendAction(2);
      }
      
      public function requestRefreshTeams() : void
      {
         sendAction(3);
      }
      
      public function requestClaimReward(param1:int) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(4);
         bytes.writeInt(param1);
         sendPacket(SendOpCodes.NINJA_3V3_ACTION,bytes);
      }
      
      public function requestFlagOccupation(param1:int) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(5);
         bytes.writeInt(param1);
         sendPacket(SendOpCodes.NINJA_3V3_ACTION,bytes);
      }
      
      public function requestChallenge(param1:int, param2:String) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(6);
         bytes.writeInt(param1);
         bytes.writeUTF(param2 ? param2 : "");
         sendPacket(SendOpCodes.NINJA_3V3_ACTION,bytes);
      }
      
      public function requestAcceptChallenge(param1:int) : void
      {
         sendIntAction(7,param1);
      }
      
      public function requestRefuseChallenge(param1:int) : void
      {
         sendIntAction(8,param1);
      }
      
      public function requestCreateTeam(param1:String) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(9);
         bytes.writeUTF(param1 ? param1 : "");
         sendPacket(SendOpCodes.NINJA_3V3_ACTION,bytes);
      }
      
      public function requestSearchPlayers(param1:String) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(10);
         bytes.writeUTF(param1 ? param1 : "");
         sendPacket(SendOpCodes.NINJA_3V3_ACTION,bytes);
      }
      
      public function requestInvitePlayer(param1:int) : void
      {
         sendIntAction(11,param1);
      }
      
      public function requestAcceptTeamInvite(param1:int) : void
      {
         sendIntAction(12,param1);
      }
      
      public function requestRefuseTeamInvite(param1:int) : void
      {
         sendIntAction(13,param1);
      }
      
      public function requestLeaveTeam() : void
      {
         sendAction(14);
      }
      
      public function requestKickMember(param1:int) : void
      {
         sendIntAction(15,param1);
      }
      
      public function requestDisbandTeam() : void
      {
         sendAction(16);
      }
      
      public function requestTeamDetail(param1:int) : void
      {
         sendIntAction(17,param1);
      }
      
      public function requestApplyTeam(param1:int) : void
      {
         sendIntAction(18,param1);
      }
      
      public function requestAcceptApplication(param1:int, param2:int) : void
      {
         sendTwoIntAction(19,param1,param2);
      }
      
      public function requestRefuseApplication(param1:int, param2:int) : void
      {
         sendTwoIntAction(20,param1,param2);
      }
      
      public function requestRankings() : void
      {
         sendAction(21);
      }
      
      public function requestBracket() : void
      {
         sendAction(22);
      }
      
      public function requestTournamentReady() : void
      {
         sendAction(23);
      }
      
      private function sendIntAction(param1:int, param2:int) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(param1);
         bytes.writeInt(param2);
         sendPacket(SendOpCodes.NINJA_3V3_ACTION,bytes);
      }
      
      private function sendAction(param1:int) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(param1);
         sendPacket(SendOpCodes.NINJA_3V3_ACTION,bytes);
      }
      
      private function sendTwoIntAction(param1:int, param2:int, param3:int) : void
      {
         var bytes:ByteArray = PacketCreator.getEmptyPacket();
         bytes.writeByte(param1);
         bytes.writeInt(param2);
         bytes.writeInt(param3);
         sendPacket(SendOpCodes.NINJA_3V3_ACTION,bytes);
      }
      
      private function handleAction(param1:ByteArray) : void
      {
         var managerClass:Class;
         var action:int = int(param1.readUnsignedByte());
         try
         {
            switch(action)
            {
               case 0:
                  decodeSnapshot(param1);
                  break;
               case 1:
                  channelListener.onNinja3v3_queueState(param1.readInt(),param1.readInt(),readUTFLE(param1));
                  break;
               case 2:
                  channelListener.onNinja3v3_rewardResult(param1.readInt(),param1.readInt());
                  break;
               case 3:
                  channelListener.onNinja3v3_matchCountdown(param1.readInt());
                  break;
               case 4:
                  channelListener.onNinja3v3_battleStart(decodeBattleState(param1,true));
                  break;
               case 5:
                  channelListener.onNinja3v3_battleUpdate(decodeBattleState(param1,false));
                  break;
               case 6:
                  channelListener.onNinja3v3_battleResult(decodeBattleResult(param1));
                  break;
               case 7:
                  channelListener.onNinja3v3_flags(decodeFlags(param1));
                  break;
               case 8:
                  channelListener.onNinja3v3_flagUpdate(param1.readInt(),param1.readInt());
                  break;
               case 9:
                  decodeChallenge(param1);
                  break;
               case 10:
                  Object(channelListener)["onNinja3v3_searchResults"](decodeSearchResults(param1));
                  break;
               case 11:
                  Object(channelListener)["onNinja3v3_teamInvite"](param1.readInt(),readUTFLE(param1),param1.readInt(),readUTFLE(param1),param1.readInt());
                  break;
               case 12:
                  Object(channelListener)["onNinja3v3_teamDetail"](decodeTeam(param1));
                  break;
               case 13:
                  Object(channelListener)["onNinja3v3_teamApplication"](param1.readInt(),param1.readInt(),readUTFLE(param1),param1.readInt());
                  break;
               case 14:
                  managerClass = getDefinitionByName("com.mxw.uifl.controls.ninja3v3.Ninja3v3ClientManager") as Class;
                  if(managerClass)
                  {
                     managerClass["getInstance"]().onTeamMembershipChanged(param1.readInt(),param1.readUnsignedByte() == 1);
                  }
                  break;
               case 15:
                  channelListener.onNinja3v3_rankings(decodeRankings(param1));
                  break;
               case 16:
                  channelListener.onNinja3v3_bracket(decodeBracket(param1));
            }
         }
         catch(e:Error)
         {
            API.ui.addNotice("3v3数据解析失败：" + e.toString());
            reportDecodingError(e);
         }
      }
      
      private function decodeSnapshot(param1:ByteArray) : void
      {
         var data:Object = {};
         data.enabled = param1.readUnsignedByte() == 1;
         data.open = param1.readUnsignedByte() == 1;
         data.activityRemain = param1.readInt();
         data.seasonRemain = param1.readInt();
         data.seasonId = readUTFLE(param1);
         data.seasonName = readUTFLE(param1);
         data.seasonBegin = readUTFLE(param1);
         data.seasonEnd = readUTFLE(param1);
         data.dailyTime = readUTFLE(param1);
         data.registrationOpen = param1.readUnsignedByte() == 1;
         data.registrationRemain = param1.readInt();
         data.registrationTime = readUTFLE(param1);
         data.requiredChannelId = param1.readInt();
         data.channelEligible = param1.readUnsignedByte() == 1;
         data.requiredLevel = param1.readInt();
         data.mapReady = param1.readUnsignedByte() == 1;
         data.participantCount = param1.readInt();
         data.matchCount = param1.readInt();
         data.queueState = param1.readInt();
         data.matches = param1.readInt();
         data.wins = param1.readInt();
         data.score = param1.readInt();
         data.teamWins = param1.readInt();
         data.winStreak = param1.readInt();
         data.maxWinStreak = param1.readInt();
         data.claimedMask = param1.readInt();
         data.partyId = param1.readInt();
         data.teamName = readUTFLE(param1);
         data.leaderId = param1.readInt();
         data.members = readMembers(param1);
         data.otherTeams = readOtherTeams(param1);
         data.rewards = readRewards(param1);
         data.teamSize = param1.bytesAvailable >= 4 ? param1.readInt() : 3;
         applyRewardClaimCounts(param1,data.rewards);
         data.tournamentLockTime = param1.bytesAvailable >= 2 ? readUTFLE(param1) : "未配置";
         data.qualifierLocked = param1.bytesAvailable >= 1 && param1.readUnsignedByte() == 1;
         if(channelListener)
         {
            channelListener.onNinja3v3_snapshot(data);
         }
      }
      
      private function readMembers(param1:ByteArray) : Array
      {
         var result:Array = [];
         var count:int = param1.readInt();
         var i:int = 0;
         while(i < count)
         {
            result.push({
               "charId":param1.readInt(),
               "face":param1.readInt(),
               "name":readUTFLE(param1),
               "level":param1.readInt(),
               "job":param1.readInt(),
               "family":readUTFLE(param1),
               "mapId":param1.readInt(),
               "channelId":param1.readInt(),
               "online":param1.readUnsignedByte() == 1,
               "leader":param1.readUnsignedByte() == 1
            });
            i++;
         }
         return result;
      }
      
      private function readOtherTeams(param1:ByteArray) : Array
      {
         var result:Array = [];
         var count:int = param1.readInt();
         var i:int = 0;
         while(i < count)
         {
            result.push({
               "partyId":param1.readInt(),
               "teamName":readUTFLE(param1),
               "leaderId":param1.readInt(),
               "face":param1.readInt(),
               "leaderName":readUTFLE(param1),
               "level":param1.readInt(),
               "memberCount":param1.readInt(),
               "family":readUTFLE(param1),
               "online":param1.readUnsignedByte() == 1
            });
            i++;
         }
         return result;
      }
      
      private function readRewards(param1:ByteArray) : Array
      {
         var result:Array = [];
         var count:int = param1.readInt();
         var i:int = 0;
         while(i < count)
         {
            result.push({
               "index":param1.readInt(),
               "name":readUTFLE(param1),
               "description":readUTFLE(param1),
               "target":param1.readInt(),
               "current":param1.readInt(),
               "status":param1.readInt(),
               "itemId":param1.readInt(),
               "itemCount":param1.readInt(),
               "gold":param1.readInt(),
               "fame":param1.readInt()
            });
            i++;
         }
         return result;
      }
      
      private function applyRewardClaimCounts(param1:ByteArray, param2:Array) : void
      {
         var i:int = 0;
         while(i < param2.length)
         {
            var reward:Object = param2[i];
            reward.claimedCount = int(reward.status) == 2 ? 1 : 0;
            reward.claimLimit = 1;
            i++;
         }
         if(param1.bytesAvailable < 4)
         {
            return;
         }
         var count:int = param1.readInt();
         i = 0;
         while(i < count && param1.bytesAvailable >= 12)
         {
            var rewardIndex:int = param1.readInt();
            var claimedCount:int = param1.readInt();
            var claimLimit:int = param1.readInt();
            var j:int = 0;
            while(j < param2.length)
            {
               reward = param2[j];
               if(int(reward.index) == rewardIndex)
               {
                  reward.claimedCount = Math.max(0,claimedCount);
                  reward.claimLimit = Math.max(1,claimLimit);
                  break;
               }
               j++;
            }
            i++;
         }
      }
      
      private function decodeBattleState(param1:ByteArray, param2:Boolean) : Object
      {
         var data:Object = {};
         if(param2)
         {
            data.matchId = param1.readInt();
            data.team = param1.readInt();
         }
         data.remain = param1.readInt();
         data.yellowScore = param1.readInt();
         data.blueScore = param1.readInt();
         data.players = [];
         var count:int = param1.readInt();
         var i:int = 0;
         while(i < count)
         {
            data.players.push({
               "charId":param1.readInt(),
               "name":readUTFLE(param1),
               "team":param1.readInt(),
               "kills":param1.readInt(),
               "deaths":param1.readInt(),
               "flags":param1.readInt()
            });
            i++;
         }
         data.yellowTeamName = param1.bytesAvailable >= 2 ? readUTFLE(param1) : "战队一";
         data.blueTeamName = param1.bytesAvailable >= 2 ? readUTFLE(param1) : "战队二";
         return data;
      }
      
      private function decodeChallenge(param1:ByteArray) : void
      {
         var partyId:int = param1.readInt();
         var leaderName:String = readUTFLE(param1);
         var teamName:String = param1.bytesAvailable >= 2 ? readUTFLE(param1) : "";
         var declaration:String = param1.bytesAvailable >= 2 ? readUTFLE(param1) : "愿以羁绊之名，与你一决胜负！";
         var remain:int = param1.bytesAvailable >= 4 ? param1.readInt() : 30;
         channelListener.onNinja3v3_challenge(partyId,leaderName,teamName,declaration,remain);
      }
      
      private function decodeRankings(param1:ByteArray) : Object
      {
         var data:Object = {};
         data.seasonName = readUTFLE(param1);
         data.updatedAt = readUTFLE(param1);
         data.myPlayerRank = param1.readInt();
         data.myTeamRank = param1.readInt();
         data.players = [];
         var count:int = param1.readInt();
         var i:int = 0;
         while(i < count)
         {
            data.players.push({
               "rank":param1.readInt(),
               "charId":param1.readInt(),
               "name":readUTFLE(param1),
               "level":param1.readInt(),
               "score":param1.readInt(),
               "wins":param1.readInt(),
               "matches":param1.readInt()
            });
            i++;
         }
         data.teams = [];
         count = param1.readInt();
         i = 0;
         while(i < count)
         {
            data.teams.push({
               "rank":param1.readInt(),
               "teamId":param1.readInt(),
               "teamName":readUTFLE(param1),
               "leaderName":readUTFLE(param1),
               "memberCount":param1.readInt(),
               "score":param1.readInt(),
               "wins":param1.readInt(),
               "matches":param1.readInt()
            });
            i++;
         }
         return data;
      }
      
      private function decodeBattleResult(param1:ByteArray) : Object
      {
         var data:Object = {
            "winner":param1.readInt(),
            "team":param1.readInt(),
            "yellowScore":param1.readInt(),
            "blueScore":param1.readInt(),
            "kills":param1.readInt(),
            "deaths":param1.readInt(),
            "flags":param1.readInt(),
            "reason":readUTFLE(param1)
         };
         data.yellowTeamName = param1.bytesAvailable >= 2 ? readUTFLE(param1) : "战队一";
         data.blueTeamName = param1.bytesAvailable >= 2 ? readUTFLE(param1) : "战队二";
         data.exitCountdown = param1.bytesAvailable >= 4 ? param1.readInt() : 8;
         data.mode = param1.bytesAvailable >= 4 ? param1.readInt() : 1;
         return data;
      }
      
      private function decodeBracket(param1:ByteArray) : Object
      {
         var data:Object = {};
         data.enabled = param1.readUnsignedByte() == 1;
         data.state = param1.readInt();
         data.seasonName = readUTFLE(param1);
         data.drawAt = readUTFLE(param1);
         data.requiredTeams = param1.readInt();
         data.qualifiedCount = param1.readInt();
         data.myTeamId = param1.readInt();
         data.myQualified = param1.readUnsignedByte() == 1;
         data.myMatchId = param1.readInt();
         data.myReady = param1.readUnsignedByte() == 1;
         data.canReady = param1.readUnsignedByte() == 1;
         data.championTeamId = param1.readInt();
         data.championTeamName = readUTFLE(param1);
         data.teams = [];
         var count:int = param1.readInt();
         var i:int = 0;
         while(i < count)
         {
            data.teams.push({
               "slot":param1.readInt(),
               "teamId":param1.readInt(),
               "teamName":readUTFLE(param1),
               "seedRank":param1.readInt()
            });
            i++;
         }
         data.matches = [];
         count = param1.readInt();
         i = 0;
         while(i < count)
         {
            data.matches.push({
               "matchId":param1.readInt(),
               "round":param1.readInt(),
               "slot":param1.readInt(),
               "teamAId":param1.readInt(),
               "teamBId":param1.readInt(),
               "winnerTeamId":param1.readInt(),
               "scoreA":param1.readInt(),
               "scoreB":param1.readInt(),
               "status":param1.readInt(),
               "readyA":param1.readUnsignedByte() == 1,
               "readyB":param1.readUnsignedByte() == 1,
               "scheduledAt":readUTFLE(param1)
            });
            i++;
         }
         return data;
      }
      
      private function readUTFLE(param1:ByteArray) : String
      {
         var length:int = int(param1.readUnsignedShort());
         if(param1.bytesAvailable < length)
         {
            throw new Error("3v3字符串长度越界 length=" + length + ", available=" + param1.bytesAvailable);
         }
         return param1.readUTFBytes(length);
      }
      
      private function decodeSearchResults(param1:ByteArray) : Array
      {
         var result:Array = [];
         var count:int = param1.readInt();
         var i:int = 0;
         while(i < count)
         {
            result.push({
               "charId":param1.readInt(),
               "face":param1.readInt(),
               "name":readUTFLE(param1),
               "level":param1.readInt(),
               "job":param1.readInt(),
               "family":readUTFLE(param1),
               "online":param1.readUnsignedByte() == 1,
               "channelId":param1.readInt(),
               "inTeam":param1.readUnsignedByte() == 1,
               "self":param1.readUnsignedByte() == 1
            });
            i++;
         }
         return result;
      }
      
      private function decodeTeam(param1:ByteArray) : Object
      {
         var data:Object = {};
         data.partyId = param1.readInt();
         data.teamName = readUTFLE(param1);
         data.leaderId = param1.readInt();
         data.members = readMembers(param1);
         return data;
      }
      
      private function decodeFlags(param1:ByteArray) : Array
      {
         var result:Array = [];
         var count:int = param1.readInt();
         var i:int = 0;
         while(i < count)
         {
            var flag:WarFlag = new WarFlag();
            flag.decode(param1);
            result.push(flag);
            i++;
         }
         return result;
      }
   }
}

