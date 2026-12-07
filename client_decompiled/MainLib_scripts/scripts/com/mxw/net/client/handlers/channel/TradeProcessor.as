package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.ItemCodec;
   import com.mxw.data.shop.PlayerShopItem;
   import com.mxw.data.shop.SaleInfo;
   import com.mxw.data.shop.VisitorInfo;
   import com.mxw.data.utils.ArrayCodec;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.enums.PlayerAction;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public final class TradeProcessor extends AbstractProcessor
   {
      
      private var logger_:ILogger = Log.getLogger("PlayerProcessor");
      
      public function TradeProcessor()
      {
         super();
      }
      
      private function handleAction_TradePetRemove(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var pet:CocoPet = null;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
            pet = new CocoPet();
            pet.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradePetRemove(playerSlot,pet);
         }
      }
      
      private function handleAction_TradeCocoNutsSet(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var cocoNuts:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
            cocoNuts = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradeCocoNutsSet(playerSlot,cocoNuts);
         }
      }
      
      public function requestCreatePlayerShop(param1:String, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getCreateShopRequestPacket(param1,param2);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc3_);
      }
      
      public function requestSetTradeItem(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(PlayerAction.SET_ITEMS);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc3_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.PLAYER_INTERACTION,this.handlePlayerInteractionPacket),new RegisterInfo(ReceiveOpCodes.UPDATE_CHAR_BOX,this.handleUpdateCharBoxPacket)];
      }
      
      private function handleAction_MiniBoxFull(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onPlayerShopFull();
         }
      }
      
      private function handleAction_TradeItemAdd(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var itemCodec:ItemCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
            itemCodec = new ItemCodec();
            itemCodec.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(itemCodec.value == null)
         {
            throw new Error("invalid value");
         }
         if(channelListener)
         {
            channelListener.onTradeItemAdd(playerSlot,itemCodec.value);
         }
      }
      
      public function requestInviteTrade(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getInviteTradeRequestPacket(param1);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc2_);
      }
      
      public function requestSetTradePet(param1:Number, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(PlayerAction.SET_PET);
         _loc3_.writeDouble(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc3_);
      }
      
      protected function handlePlayerInteractionPacket(param1:ByteArray) : void
      {
         var mode:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            mode = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(mode)
         {
            case 1:
               this.handleAction_TradeChat(bytes);
               break;
            case 2:
               break;
            case 3:
               this.handleAction_TradeInvite(bytes);
               break;
            case 4:
               this.handleAction_TradeCocoNutsSet(bytes);
               break;
            case 5:
               this.handleAction_TradeItemAdd(bytes);
               break;
            case 6:
               this.handleAction_TradeCashSet(bytes);
               break;
            case 21:
               this.handleAction_TradeItemRemove(bytes);
               break;
            case 22:
               this.handleAction_TradeStart(bytes);
               break;
            case 7:
               this.handleAction_TradeConfirmation(bytes);
               break;
            case 8:
               this.handleAction_TradeCompletion(bytes);
               break;
            case 9:
               this.handleAction_TradeCancel(bytes);
               break;
            case 10:
               this.handleAction_TradePetAdd(bytes);
               break;
            case 11:
               this.handleAction_TradePetRemove(bytes);
               break;
            case 12:
               this.logger_.debug("PlayerAction = 0x{0}",mode.toString(16));
               break;
            case 13:
               this.logger_.debug("PlayerAction = 0x{0}",mode.toString(16));
               break;
            case 14:
               this.handleAction_ShopChat(bytes);
               break;
            case 15:
               break;
            case 16:
               this.handleAction_ShopItemUpdate(bytes);
               break;
            case 17:
               this.handleAction_ShopVisitorAdd(bytes);
               break;
            case 18:
               this.handleAction_ShopVisitorLeave(bytes);
               break;
            case 19:
               this.handleAction_MiniBoxFull(bytes);
               break;
            case 20:
               this.handleAction_PlayerShopSaleInfo(bytes);
               break;
            default:
               this.logger_.debug("PlayerAction = 0x{0}, unknown!",mode.toString(16));
         }
      }
      
      public function requestVisitPlayerShop(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getVisitPlayerShopRequestPacket(param1);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc2_);
      }
      
      public function requestExitTrade() : void
      {
         var _loc1_:ByteArray = PacketCreator.getExitTradeRequestPacket();
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc1_);
      }
      
      private function handleAction_TradeConfirmation(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onTradeConfirmation();
         }
      }
      
      private function handleAction_TradeInvite(param1:ByteArray) : void
      {
         var cid:int = 0;
         var name:String = null;
         var bytes:ByteArray = param1;
         try
         {
            cid = bytes.readInt();
            name = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradeInvitation(cid,name);
         }
      }
      
      private function handleAction_TradeItemRemove(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var itemCodec:ItemCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
            itemCodec = new ItemCodec();
            itemCodec.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(itemCodec.value == null)
         {
            throw new Error("invalid value");
         }
         if(channelListener)
         {
            channelListener.onTradeItemRemove(playerSlot,itemCodec.value);
         }
      }
      
      public function requestConfirmTradeComplete() : void
      {
         var _loc1_:ByteArray = PacketCreator.getConfirmTradeCompleteRequestPacket();
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc1_);
      }
      
      private function handleAction_TradeCancel(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradeCancel(playerSlot);
         }
      }
      
      private function handleAction_TradeStart(param1:ByteArray) : void
      {
         var myInfo:VisitorInfo = null;
         var partnerInfo:VisitorInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            myInfo = new VisitorInfo();
            partnerInfo = new VisitorInfo();
            myInfo.decode(bytes);
            partnerInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradeStart(myInfo,partnerInfo);
         }
      }
      
      private function handleAction_ShopItemUpdate(param1:ByteArray) : void
      {
         var shopItemsCodec:ArrayCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            shopItemsCodec = new ArrayCodec(PlayerShopItem);
            shopItemsCodec.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerShopItemUpdate(shopItemsCodec.value);
         }
      }
      
      public function requestChatInPlayerShop(param1:String, param2:*) : void
      {
         var _loc3_:ByteArray = PacketCreator.getChatInPlayerShopRequestPacket(param1,param2);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc3_);
      }
      
      public function requestExitPlayerShop() : void
      {
         var _loc1_:ByteArray = PacketCreator.getExitPlayerShopRequestPacket();
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc1_);
      }
      
      private function handleAction_TradeCashSet(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var cash:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
            cash = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradeCashSet(playerSlot,cash);
         }
      }
      
      public function requestAcceptTradeInvitation(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(PlayerAction.VISIT);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc2_);
      }
      
      public function requestReomveTradeItem(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(PlayerAction.TAKE_ITEM_BACK_TRADE);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc2_);
      }
      
      public function requestLockTrade() : void
      {
         var _loc1_:ByteArray = PacketCreator.getLockTradeRequestPacket();
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc1_);
      }
      
      public function requestSetTradeCash(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getSetTradeCashRequestPacket(param1);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc2_);
      }
      
      protected function handleUpdateCharBoxPacket(param1:ByteArray) : void
      {
         var charId:int = 0;
         var cmd:int = 0;
         var shopId:int = 0;
         var description:String = null;
         var shopType:int = 0;
         var hasFreeSlot:Boolean = false;
         var bytes:ByteArray = param1;
         var callback:Function = null;
         var params:Array = [];
         try
         {
            charId = bytes.readInt();
            cmd = bytes.readByte();
            shopId = bytes.readInt();
            if(cmd == 0)
            {
               if(channelListener != null)
               {
                  callback = channelListener.onRemovePlayerShop;
                  params.push(charId,shopId);
               }
            }
            else if(cmd == 4)
            {
               description = bytes.readUTF();
               shopType = bytes.readByte();
               hasFreeSlot = bytes.readBoolean();
               if(channelListener != null)
               {
                  callback = channelListener.onSpawnPlayerShop;
                  params.push(charId,shopId,description,shopType,hasFreeSlot);
               }
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null && callback != null)
         {
            callback.apply(channelListener,params);
         }
      }
      
      private function handleAction_ShopVisitorLeave(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerShopVisitorLeave(playerSlot);
         }
      }
      
      public function requestSetTradeCocoNuts(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getSetTradeCocoNutsRequestPacket(param1);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc2_);
      }
      
      private function handleAction_ShopVisitorAdd(param1:ByteArray) : void
      {
         var visitor:VisitorInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            visitor = new VisitorInfo();
            visitor.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerShopVisitorAdd(visitor);
         }
      }
      
      public function requestReomveTradePet(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(PlayerAction.TAKE_PET_BACK_TRADE);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc2_);
      }
      
      private function handleAction_TradePetAdd(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var pet:CocoPet = null;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
            pet = new CocoPet();
            pet.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradePetAdd(playerSlot,pet);
         }
      }
      
      public function requestDeclineTradeInvitation(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(PlayerAction.DECLINE);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc2_);
      }
      
      public function requestChatInTrade(param1:String, param2:*) : void
      {
         var _loc3_:ByteArray = PacketCreator.getChatInTradeRequestPacket(param1,param2);
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc3_);
      }
      
      public function requestCreateTrade() : void
      {
         var _loc1_:ByteArray = PacketCreator.getCreateTradeRequestPacket();
         sendPacket(SendOpCodes.PLAYER_INTERACTION,_loc1_);
      }
      
      private function handleAction_TradeChat(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var name:String = null;
         var chatText:String = null;
         var tag:* = undefined;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
            name = bytes.readUTF();
            chatText = bytes.readUTF();
            tag = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradeChat(playerSlot,name,chatText,tag);
         }
      }
      
      private function handleAction_PlayerShopSaleInfo(param1:ByteArray) : void
      {
         var total:SaleInfo = null;
         var arrayCodec:ArrayCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            total = new SaleInfo();
            total.decode(bytes);
            arrayCodec = new ArrayCodec(SaleInfo);
            arrayCodec.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerShopSaleInfo(total,arrayCodec.value);
         }
      }
      
      private function handleAction_ShopChat(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var chatText:String = null;
         var tag:* = undefined;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
            chatText = bytes.readUTF();
            tag = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPlayerShopChat(playerSlot,chatText,tag);
         }
      }
      
      private function handleAction_TradeCompletion(param1:ByteArray) : void
      {
         var playerSlot:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            playerSlot = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onTradeCompletion(playerSlot);
         }
      }
   }
}

