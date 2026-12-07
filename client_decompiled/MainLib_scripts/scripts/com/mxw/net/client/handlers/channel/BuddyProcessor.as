package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.buddy.BuddyEntry;
   import com.mxw.data.buddy.BuddyEntryList;
   import com.mxw.data.enums.BuddyListCmd;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public final class BuddyProcessor extends AbstractProcessor
   {
      
      public function BuddyProcessor()
      {
         super();
      }
      
      public function requestBanBuddyByName(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getBanBuddyByNameRequestPacket(param1);
         sendPacket(SendOpCodes.BUDDYLIST_MODIFY,_loc2_);
      }
      
      public function requestRemoveBuddy(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getRemoveBuddyRequestPacket(param1);
         sendPacket(SendOpCodes.BUDDYLIST_MODIFY,_loc2_);
      }
      
      public function requestAddBuddy(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getAddBuddyRequestPacket(param1);
         sendPacket(SendOpCodes.BUDDYLIST_MODIFY,_loc2_);
      }
      
      public function requestBanBuddy(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getBanBuddyRequestPacket(param1);
         sendPacket(SendOpCodes.BUDDYLIST_MODIFY,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.BUDDYLIST,this.handleBuddyListPacket)];
      }
      
      public function requestRemoveRecentBuddy(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getRemoveRecentBuddyRequestPacket(param1);
         sendPacket(SendOpCodes.BUDDYLIST_MODIFY,_loc2_);
      }
      
      protected function handleBuddyListPacket(param1:ByteArray) : void
      {
         var buddyList:BuddyEntryList = null;
         var entry:BuddyEntry = null;
         var characterId:int = 0;
         var channelId:int = 0;
         var capacity:int = 0;
         var banList:BuddyEntryList = null;
         var recentList:BuddyEntryList = null;
         var buddyEntry:BuddyEntry = null;
         var bytes:ByteArray = param1;
         var cmd:int = int(bytes.readUnsignedByte());
         if(BuddyListCmd.UPDATE_BUDDYLIST == cmd)
         {
            try
            {
               buddyList = new BuddyEntryList();
               buddyList.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onBuddyListUpdate(buddyList);
            }
         }
         else if(BuddyListCmd.REQUEST_ADD == cmd)
         {
            try
            {
               entry = new BuddyEntry();
               entry.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onBuddyListRequestAdd(entry);
            }
         }
         else if(BuddyListCmd.UPDATE_BUDDY_CHANNEL == cmd)
         {
            try
            {
               characterId = bytes.readInt();
               channelId = bytes.readInt();
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onBuddyChannelUpdate(characterId,channelId);
            }
         }
         else if(BuddyListCmd.UPDATE_BUDDY_CAPACITY == cmd)
         {
            try
            {
               capacity = int(bytes.readUnsignedByte());
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onBuddyCapacityUpdate(capacity);
            }
         }
         else if(BuddyListCmd.UPDATE_BAN_LIST == cmd)
         {
            try
            {
               banList = new BuddyEntryList();
               banList.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onBuddyBanListUpdate(banList);
            }
         }
         else if(BuddyListCmd.UPDATE_RECENT_LIST == cmd)
         {
            try
            {
               recentList = new BuddyEntryList();
               recentList.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onBuddyRecentListUpdate(recentList);
            }
         }
         else if(BuddyListCmd.UPDATE_BUDDY_ENTRY == cmd)
         {
            try
            {
               buddyEntry = new BuddyEntry();
               buddyEntry.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onBuddyEntryUpdate(buddyEntry);
            }
         }
         else if(BuddyListCmd.EM_CAPACITY_FULL == cmd)
         {
            if(channelListener)
            {
               channelListener.onBuddyCapacityFull();
            }
         }
         else if(BuddyListCmd.EM_BUDDY_CAPACITY_FULL == cmd)
         {
            if(channelListener)
            {
               channelListener.onBuddyOtherCapacityFull();
            }
         }
         else if(BuddyListCmd.EM_BUDDY_NON_VISIBLE == cmd)
         {
            if(channelListener)
            {
               channelListener.onBuddyNonVisible();
            }
         }
         else if(BuddyListCmd.EM_CHARACTER_NON_EXIST == cmd)
         {
            if(channelListener)
            {
               channelListener.onBuddyCharNotExist();
            }
         }
         else if(BuddyListCmd.ADD_BUDDY_FAILURE == cmd)
         {
            if(channelListener)
            {
               channelListener.onAddBuddyFailure();
            }
         }
         else if(BuddyListCmd.BUDDY_ADDED == cmd)
         {
            try
            {
               buddyEntry = new BuddyEntry();
               buddyEntry.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onBuddyAdded(buddyEntry);
            }
         }
         else if(BuddyListCmd.OTHER_BUDDY_ADDED_YOU == cmd)
         {
            try
            {
               buddyEntry = new BuddyEntry();
               buddyEntry.decode(bytes);
            }
            catch(e:Error)
            {
               reportDecodingError(e);
               return;
            }
            if(channelListener)
            {
               channelListener.onOtherBuddyAddedYou(buddyEntry);
            }
         }
      }
      
      public function requestUnbanBuddy(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getUnbanBuddyRequestPacket(param1);
         sendPacket(SendOpCodes.BUDDYLIST_MODIFY,_loc2_);
      }
      
      public function reqeustAcceptBuddy(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getAcceptBuddyRequestPacket(param1);
         sendPacket(SendOpCodes.BUDDYLIST_MODIFY,_loc2_);
      }
   }
}

