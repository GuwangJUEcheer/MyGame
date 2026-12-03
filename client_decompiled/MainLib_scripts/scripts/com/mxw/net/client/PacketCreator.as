package com.mxw.net.client
{
   import com.mxw.data.AttackInfo;
   import com.mxw.data.CharacterCreateInfo;
   import com.mxw.data.CocoStatItemList;
   import com.mxw.data.Int32List;
   import com.mxw.data.MagnetMonster;
   import com.mxw.data.TakeDamageInfo;
   import com.mxw.data.enums.PartyOperationType;
   import com.mxw.data.keymap.CocoKeyChangeList;
   import com.mxw.data.movement.MovementList;
   import com.mxw.data.npc.cmd.NPCTalkCommand;
   import com.mxw.data.skill.SkillEffectInfo;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.data.summon.MoveSummonInfo;
   import com.mxw.data.summon.SummonAttackInfo;
   import com.mxw.data.utils.ArrayCodec;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.enums.CashShopAction;
   import com.mxw.net.client.enums.GuildAction;
   import com.mxw.net.client.enums.MessengerAction;
   import com.mxw.net.client.enums.PlayerAction;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   import flash.utils.Endian;
   
   public class PacketCreator
   {
      
      public function PacketCreator()
      {
         super();
      }
      
      public static function getAcceptInvitationRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PartyOperationType.ACCEPT_INVITATION);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getDistributeAutoApRequestPacket(param1:CocoStatItemList) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getPetSpawnRequestPacket(param1:int, param2:Boolean) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(param1);
         _loc3_.writeByte(param2 ? 1 : 0);
         return _loc3_;
      }
      
      public static function getDeleteCharPacket(param1:int, param2:String) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeInt(param1);
         _loc3_.writeUTF(param2);
         return _loc3_;
      }
      
      public static function getCashShopGiftPackageRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(CashShopAction.ACTION_GIFT_PACKAGE);
         _loc3_.writeByte(param1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getChangeEmblemPacket(param1:int, param2:int, param3:int, param4:int) : ByteArray
      {
         var _loc5_:ByteArray = createBuffer();
         _loc5_.writeByte(GuildAction.ACTION_CHANGE_EMBLEM);
         _loc5_.writeShort(param1);
         _loc5_.writeByte(param2);
         _loc5_.writeShort(param3);
         _loc5_.writeByte(param4);
         return _loc5_;
      }
      
      public static function getCreateGuildPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(GuildAction.ACTION_CREATE);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getCashShopUpdateWishListRequestPacket(param1:Int32List) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(CashShopAction.ACTION_UPDATE_WISHLIST);
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getNPCShopOnekeySellRequestPacket(param1:int, param2:int, param3:int, param4:int = 1) : ByteArray
      {
         var _loc5_:ByteArray = createBuffer();
         _loc5_.writeByte(5);
         _loc5_.writeInt(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeInt(param3);
         _loc5_.writeInt(param4);
         return _loc5_;
      }
      
      public static function getQueryPartyOnMapRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PartyOperationType.QUERY_PARTY_ON_MAP);
         return _loc1_;
      }
      
      public static function getPetFeedRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getUnbanBuddyRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(6);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getVisitedMapsPacket() : ByteArray
      {
         return createBuffer();
      }
      
      public static function getChangeRankPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(GuildAction.ACTION_CHANGE_RANK);
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2);
         return _loc3_;
      }
      
      public static function getLoginPacket(param1:String, param2:String, param3:int) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeByte(1);
         _loc4_.writeUTF(param1);
         _loc4_.writeUTF(param2);
         _loc4_.writeInt(param3);
         return _loc4_;
      }
      
      public static function getItemMoveRequestPacket(param1:int, param2:int, param3:int, param4:int) : ByteArray
      {
         var _loc5_:ByteArray = createBuffer();
         _loc5_.writeByte(param1);
         _loc5_.writeShort(param2);
         _loc5_.writeShort(param3);
         _loc5_.writeShort(param4);
         return _loc5_;
      }
      
      public static function getDisbandPartyRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PartyOperationType.DISBAND);
         return _loc1_;
      }
      
      public static function getEnterCopyPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeInt(0);
         return _loc1_;
      }
      
      public static function getInviteToGuildPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(GuildAction.ACTION_INVITE);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getSkillEffectInfoPacket(param1:SkillEffectInfo) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getRemoveRecentBuddyRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(7);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getCashShopGiftRequestPacket(param1:int, param2:int, param3:String, param4:String) : ByteArray
      {
         var _loc5_:ByteArray = createBuffer();
         _loc5_.writeByte(CashShopAction.ACTION_GIFT);
         _loc5_.writeByte(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeUTF(param3);
         _loc5_.writeUTF(param4);
         return _loc5_;
      }
      
      public static function getQuestInfoPacket() : ByteArray
      {
         return createBuffer();
      }
      
      public static function getSecretShopBuy(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(7);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getDenyPartyApplicationRequestPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(14);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getEventLoopActionPacket(param1:int, param2:int, param3:int) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeByte(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeShort(param3);
         return _loc4_;
      }
      
      public static function getPartyMemberApplicationPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PartyOperationType.PARTYMEMBER_APPLICATION);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getCreateMessengerPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(MessengerAction.ACTION_OPEN);
         _loc1_.writeInt(0);
         return _loc1_;
      }
      
      public static function getDistributeApRequestPacket(param1:int, param2:int, param3:int, param4:int) : ByteArray
      {
         var _loc5_:ByteArray = createBuffer();
         _loc5_.writeShort(param1);
         _loc5_.writeShort(param2);
         _loc5_.writeShort(param3);
         _loc5_.writeShort(param4);
         return _loc5_;
      }
      
      public static function getChannelChatRequestPacket(param1:String, param2:*) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeShort(1);
         _loc3_.writeUTF(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         return _loc3_;
      }
      
      public static function getSecretShopOpen() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(6);
         return _loc1_;
      }
      
      public static function getInviteRequestPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PartyOperationType.INVITE);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getDenyGuildInvitationPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getMultiChatRequestPacket(param1:int, param2:Int32List, param3:String, param4:*) : ByteArray
      {
         var _loc5_:ByteArray = createBuffer();
         _loc5_.writeByte(param1);
         param2.encode(_loc5_);
         _loc5_.writeUTF(param3);
         DataUtil.writeObjectAsBuffer(_loc5_,param4);
         return _loc5_;
      }
      
      public static function getOpenCopyPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getLeaveCopyPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getNPCTalkRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getInviteToMessengerPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(MessengerAction.ACTION_INVITE);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getCreatePartyRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PartyOperationType.CREATE);
         return _loc1_;
      }
      
      public static function getChangeNoticePacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(GuildAction.ACTION_CHANGE_NOTICE);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getExitMessengerPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(MessengerAction.ACTION_EXIT);
         return _loc1_;
      }
      
      public static function getWhisperFindPlayerRequestPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(1);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getAttackInfoRequestPacket(param1:AttackInfo) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getPetLootRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getInviteTradeRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PlayerAction.INVITE);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getUseItemRequestPacket(param1:int, param2:int, param3:Object = null, param4:Boolean = false) : ByteArray
      {
         var _loc5_:ByteArray = createBuffer();
         _loc5_.writeShort(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeByte(param4 ? 1 : 0);
         DataUtil.writeObjectAsBuffer(_loc5_,param3);
         return _loc5_;
      }
      
      public static function getQueryPartyInfoRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PartyOperationType.QUERY_PARTY_INFO);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getCashShopEnlargeStorageWithItemRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(CashShopAction.ACTION_ENLARGE_STORAGE);
         _loc3_.writeByte(param1);
         _loc3_.writeByte(1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getPlayerUpdateRequestPacket() : ByteArray
      {
         return createBuffer();
      }
      
      public static function getPlayerLoggedInRequestPacket(param1:int, param2:int, param3:int, param4:int, param5:int) : ByteArray
      {
         var _loc6_:ByteArray = createBuffer();
         _loc6_.writeInt(param1);
         _loc6_.writeInt(param2);
         _loc6_.writeInt(param3);
         _loc6_.writeInt(param4);
         _loc6_.writeInt(param5);
         return _loc6_;
      }
      
      private static function createBuffer() : ByteArray
      {
         var _loc1_:ByteArray = new ByteArray();
         _loc1_.endian = Endian.LITTLE_ENDIAN;
         return _loc1_;
      }
      
      public static function getGiveFameRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeInt(param1);
         _loc3_.writeByte(param2);
         return _loc3_;
      }
      
      public static function getSetTradeCocoNutsRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PlayerAction.SET_COCONUTS);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getSpecialMoveRequestPacket(param1:SkillInfo, param2:Point, param3:Array = null, param4:int = 0) : ByteArray
      {
         var _loc6_:ArrayCodec = null;
         var _loc5_:ByteArray = createBuffer();
         if(param2 == null)
         {
            param2 = new Point(0,0);
         }
         _loc5_.writeShort(param2.x);
         _loc5_.writeShort(param2.y);
         param1.encode(_loc5_);
         if(param3 != null)
         {
            _loc6_ = new ArrayCodec(MagnetMonster);
            _loc6_.value = param3;
            _loc6_.encode(_loc5_);
            _loc5_.writeByte(param4);
         }
         return _loc5_;
      }
      
      private static function __trade__() : void
      {
      }
      
      public static function getMoveToNpcMapPacket(param1:int, param2:int, param3:int, param4:Boolean, param5:Boolean = true) : ByteArray
      {
         var _loc6_:ByteArray = createBuffer();
         _loc6_.writeInt(param1);
         _loc6_.writeInt(param2);
         _loc6_.writeInt(param3);
         _loc6_.writeInt(param4 ? 1 : 0);
         _loc6_.writeInt(param5 ? 1 : 0);
         return _loc6_;
      }
      
      public static function getCashShopFriendRingRequestPacket(param1:int, param2:String, param3:String) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeByte(CashShopAction.ACTION_FRIEND_RING);
         _loc4_.writeInt(param1);
         _loc4_.writeUTF(param2);
         _loc4_.writeUTF(param3);
         return _loc4_;
      }
      
      public static function getConfirmTradeCompleteRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PlayerAction.CONFIRM);
         return _loc1_;
      }
      
      public static function getCashShopEnlargeInventoryWithItemRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(CashShopAction.ACTION_ENLARGE_INVENTORY);
         _loc3_.writeByte(param1);
         _loc3_.writeByte(1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getAcceptBuddyRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(2);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getCashShopBuyRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(CashShopAction.ACTION_BUY);
         _loc3_.writeByte(param1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getVisitPlayerShopRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PlayerAction.VISIT);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getLockTradeRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PlayerAction.LOCK);
         return _loc1_;
      }
      
      public static function getAcceptInviteToGuildPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(GuildAction.ACTION_ACCETP);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getDamageReactorRequestPacket(param1:int, param2:int, param3:int) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeInt(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeShort(param3);
         return _loc4_;
      }
      
      public static function getNPCShopRechargeItemRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(2);
         _loc2_.writeShort(param1);
         return _loc2_;
      }
      
      public static function getCashShopMarriageRingRequestPacket(param1:int, param2:String, param3:String) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeByte(CashShopAction.ACTION_MARRIAGE_RING);
         _loc4_.writeInt(param1);
         _loc4_.writeUTF(param2);
         _loc4_.writeUTF(param3);
         return _loc4_;
      }
      
      public static function getMovePetRequestPacket(param1:int, param2:Point, param3:MovementList) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeInt(param1);
         _loc4_.writeShort(param2.x);
         _loc4_.writeShort(param2.y);
         param3.encode(_loc4_);
         return _loc4_;
      }
      
      public static function getChangeChannelRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(param1);
         return _loc2_;
      }
      
      public static function getFeedBackPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getUpdatePartyNameRequestPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PartyOperationType.UPDATE_PARTY_NAME);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getSecretShopRefresh() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(8);
         return _loc1_;
      }
      
      public static function getCashShopBuyQuestItemRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(CashShopAction.ACTION_QUEST_ITEM);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getBanBuddyRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(4);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getTakeDamageRequestPacket(param1:TakeDamageInfo) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getExitPlayerShopRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PlayerAction.EXIT);
         return _loc1_;
      }
      
      public static function getSendMessageInMessengerPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(MessengerAction.ACTION_MESSAGE);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getItemPickupRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getKeymapChangeRequestPacket(param1:CocoKeyChangeList) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(0);
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getQuestActionRequestPacket(param1:int, param2:int, param3:int, param4:int) : ByteArray
      {
         var _loc5_:ByteArray = createBuffer();
         _loc5_.writeByte(param1);
         _loc5_.writeInt(param2);
         if(param3 > 0)
         {
            _loc5_.writeInt(param3);
            if(param4 >= 0)
            {
               _loc5_.writeInt(param4);
            }
         }
         return _loc5_;
      }
      
      public static function getPetChatRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeInt(param1);
         _loc3_.writeShort(param2);
         return _loc3_;
      }
      
      public static function getDeclineInviteToMessengerPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(MessengerAction.ACTION_DECLINE);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getNPCShopSellAllNormalEquips(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(4);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getLeavePartyRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PartyOperationType.LEAVE);
         return _loc1_;
      }
      
      public static function getLeaveGuildPacket(param1:int, param2:String) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(GuildAction.ACTION_LEAVING);
         _loc3_.writeInt(param1);
         _loc3_.writeUTF(param2);
         return _loc3_;
      }
      
      public static function getDeleteNotePacket(param1:Int32List) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(1);
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getAddBuddyRequestPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(1);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getCreateTradeRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PlayerAction.CREATE);
         _loc1_.writeByte(3);
         return _loc1_;
      }
      
      public static function getTouchReactorRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getNPCShopBuyItemRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(0);
         _loc3_.writeInt(param1);
         _loc3_.writeShort(param2);
         return _loc3_;
      }
      
      public static function getMonsterCarnivalRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(param1);
         _loc3_.writeByte(param2);
         return _loc3_;
      }
      
      public static function getExpelFromGuildPacket(param1:int, param2:String) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(GuildAction.ACTION_EXPEL);
         _loc3_.writeInt(param1);
         _loc3_.writeUTF(param2);
         return _loc3_;
      }
      
      public static function getAcceptApplicationRequestPacket(param1:int, param2:String) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(PartyOperationType.ACCEPT_APPLICATION);
         _loc3_.writeInt(param1);
         _loc3_.writeUTF(param2);
         return _loc3_;
      }
      
      public static function getExitTradeRequestPacket() : ByteArray
      {
         var _loc1_:ByteArray = createBuffer();
         _loc1_.writeByte(PlayerAction.EXIT);
         return _loc1_;
      }
      
      public static function getSummonAttackInfoRequestPacket(param1:SummonAttackInfo) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getChatInPlayerShopRequestPacket(param1:String, param2:*) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(PlayerAction.CHAT);
         _loc3_.writeUTF(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         return _loc3_;
      }
      
      public static function getHealOverTimePacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeShort(param1);
         _loc3_.writeShort(param2);
         return _loc3_;
      }
      
      public static function getNPCShopSellItemRequestPacket(param1:int, param2:int, param3:int) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeByte(1);
         _loc4_.writeShort(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeShort(param3);
         return _loc4_;
      }
      
      public static function getDropCocoNutsRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getMakeAliveRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(param1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getDenyPartyInvitationRequestPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(13);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getJoinMessengerPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(MessengerAction.ACTION_OPEN);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getWhisperTalkRequestPacket(param1:String, param2:String, param3:*) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeByte(2);
         _loc4_.writeUTF(param1);
         _loc4_.writeUTF(param2);
         DataUtil.writeObjectAsBuffer(_loc4_,param3);
         return _loc4_;
      }
      
      public static function getMoveSummonInfoRequestPacket(param1:MoveSummonInfo) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getDistributeSpRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getCharacterListRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(param1);
         _loc3_.writeByte(param2);
         return _loc3_;
      }
      
      public static function getChangeMapRequestPacket(param1:int, param2:int, param3:int) : ByteArray
      {
         var _loc4_:ByteArray = createBuffer();
         _loc4_.writeByte(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         return _loc4_;
      }
      
      public static function getExpelRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PartyOperationType.EXPEL);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getLoginPacketFromUrl(param1:Object) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(2);
         DataUtil.writeObjectAsBuffer(_loc2_,param1);
         return _loc2_;
      }
      
      public static function getSetTradeCashRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PlayerAction.SET_CASH);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getCashShopEnlargeInventoryRequestPacket(param1:int, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(CashShopAction.ACTION_ENLARGE_INVENTORY);
         _loc3_.writeByte(param1);
         _loc3_.writeByte(0);
         _loc3_.writeByte(param2);
         return _loc3_;
      }
      
      public static function getMovePlayerRequestPacket(param1:MovementList) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getCharSearchRequestPacket(param1:int, param2:String) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeInt(param1);
         _loc3_.writeByte(1);
         _loc3_.writeUTF(param2);
         return _loc3_;
      }
      
      public static function getGetCopyGain(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getCreateShopRequestPacket(param1:String, param2:int) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(PlayerAction.CREATE);
         _loc3_.writeByte(4);
         _loc3_.writeUTF(param1);
         _loc3_.writeInt(param2);
         return _loc3_;
      }
      
      public static function getChangeGuildRankTitlesPacket(param1:String, param2:String, param3:String, param4:String, param5:String) : ByteArray
      {
         var _loc6_:ByteArray = createBuffer();
         _loc6_.writeByte(GuildAction.ACTION_CHANGE_RANKTITLES);
         _loc6_.writeUTF(param1);
         _loc6_.writeUTF(param2);
         _loc6_.writeUTF(param3);
         _loc6_.writeUTF(param4);
         _loc6_.writeUTF(param5);
         return _loc6_;
      }
      
      public static function getCashShopEnlargeStorageRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(CashShopAction.ACTION_ENLARGE_STORAGE);
         _loc2_.writeByte(param1);
         _loc2_.writeByte(0);
         return _loc2_;
      }
      
      public static function getSelectCharacterRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getChatInTradeRequestPacket(param1:String, param2:*) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeByte(PlayerAction.CHAT);
         _loc3_.writeUTF(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         return _loc3_;
      }
      
      public static function getCreateCharacterRequestPacket(param1:CharacterCreateInfo) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getChangeLeaderRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(PartyOperationType.CHANGE_LEADER);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getRemoveBuddyRequestPacket(param1:int) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         return _loc2_;
      }
      
      public static function getGeneralChatRequestPacket(param1:String, param2:*) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeUTF(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         return _loc3_;
      }
      
      public static function getBanBuddyByNameRequestPacket(param1:String) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(5);
         _loc2_.writeUTF(param1);
         return _loc2_;
      }
      
      public static function getNPCMoreTalkRequestPacket(param1:NPCTalkCommand) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         param1.encode(_loc2_);
         return _loc2_;
      }
      
      public static function getCharSearchInMapRequestPacket(param1:int, param2:Object = null) : ByteArray
      {
         var _loc3_:ByteArray = createBuffer();
         _loc3_.writeInt(param1);
         _loc3_.writeByte(2);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         return _loc3_;
      }
      
      public static function getNPCShopBuyXiaoHao(param1:Boolean) : ByteArray
      {
         var _loc2_:ByteArray = createBuffer();
         _loc2_.writeByte(3);
         _loc2_.writeByte(param1 ? 1 : 0);
         return _loc2_;
      }
      
      public static function getEmptyPacket() : ByteArray
      {
         return createBuffer();
      }
      
      private function __buddy__() : void
      {
      }
      
      private function __shop__() : void
      {
      }
   }
}

