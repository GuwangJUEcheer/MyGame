package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.shop.NPCShopInfo;
   import com.mxw.data.shop.SecretShopInfo;
   import com.mxw.data.shop.ShopConfirmInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public final class NPCShopProcessor extends AbstractProcessor
   {
      
      public function NPCShopProcessor()
      {
         super();
      }
      
      public function requestNpcShopSellAllNormalEquips(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getNPCShopSellAllNormalEquips(param1,param2);
         sendPacket(SendOpCodes.NPC_SHOP,_loc3_);
      }
      
      public function requestNPCShopRechargeItem(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getNPCShopRechargeItemRequestPacket(param1);
         sendPacket(SendOpCodes.NPC_SHOP,_loc2_);
      }
      
      public function requestSecretShopRefresh() : void
      {
         var _loc1_:ByteArray = PacketCreator.getSecretShopRefresh();
         sendPacket(SendOpCodes.NPC_SHOP,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.OPEN_SECRET_SHOP,this.handleOpenSecretShopPacket),new RegisterInfo(ReceiveOpCodes.OPEN_NPC_SHOP,this.handleOpenNPCShopPacket),new RegisterInfo(ReceiveOpCodes.CONFIRM_SHOP_TRANSACTION,this.handleConfirmShopTransactionPacket)];
      }
      
      protected function handleOpenNPCShopPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var npcShop:NPCShopInfo = new NPCShopInfo();
         try
         {
            npcShop.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenNPCShop(npcShop);
         }
      }
      
      protected function handleOpenSecretShopPacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var secretShop:SecretShopInfo = new SecretShopInfo();
         try
         {
            secretShop.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenSecretShop(secretShop);
         }
      }
      
      protected function handleConfirmShopTransactionPacket(param1:ByteArray) : void
      {
         var confirm:ShopConfirmInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            confirm = new ShopConfirmInfo();
            confirm.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onConfirmShopTransaction(confirm);
         }
      }
      
      public function requestSecretShopBuy(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getSecretShopBuy(param1);
         sendPacket(SendOpCodes.NPC_SHOP,_loc2_);
      }
      
      public function requestNPCShopSellItem(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getNPCShopSellItemRequestPacket(param1,param2,param3);
         sendPacket(SendOpCodes.NPC_SHOP,_loc4_);
      }
      
      public function requestNpcShopOnekeySellEquips(param1:int, param2:int, param3:int, param4:int = 1) : void
      {
         var _loc5_:ByteArray = PacketCreator.getNPCShopOnekeySellRequestPacket(param1,param2,param3,param4);
         sendPacket(SendOpCodes.NPC_SHOP,_loc5_);
      }
      
      public function requestNPCShopBuyItem(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getNPCShopBuyItemRequestPacket(param1,param2);
         sendPacket(SendOpCodes.NPC_SHOP,_loc3_);
      }
      
      public function requestNpcShopBuyXiaoHao(param1:Boolean) : void
      {
         var _loc2_:ByteArray = PacketCreator.getNPCShopBuyXiaoHao(param1);
         sendPacket(SendOpCodes.NPC_SHOP,_loc2_);
      }
      
      public function requestSecretShopOpen() : void
      {
         var _loc1_:ByteArray = PacketCreator.getSecretShopOpen();
         sendPacket(SendOpCodes.NPC_SHOP,_loc1_);
      }
   }
}

