package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.auction.AuctionLotInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.uifl.controls.auction.AuctionDataManager;
   import flash.utils.ByteArray;
   
   public class AuctionProcessor extends AbstractProcessor
   {
      
      public function AuctionProcessor()
      {
         super();
      }
      
      public function requestAuctionOpenPanel() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeInt(0);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc1_);
      }
      
      public function requestAuctionListItem(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         var _loc6_:ByteArray = PacketCreator.getEmptyPacket();
         _loc6_.writeInt(1);
         _loc6_.writeShort(param1);
         _loc6_.writeInt(param2);
         _loc6_.writeInt(param3);
         _loc6_.writeInt(param4);
         _loc6_.writeInt(param5);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc6_);
      }
      
      public function requestAuctionBid(param1:int, param2:int, param3:Boolean = false) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(2);
         _loc4_.writeInt(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeBoolean(param3);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc4_);
      }
      
      public function requestAuctionClaim(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc2_);
      }
      
      public function requestAuctionCancel(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(4);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.AUCTION_ACTION,this.handleAuctionAction)];
      }
      
      private function handleAuctionAction(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         switch(_loc2_)
         {
            case 0:
               this.handleSnapshot(param1);
         }
      }
      
      private function handleSnapshot(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         var _loc3_:int = param1.readInt();
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         var _loc6_:AuctionLotInfo = null;
         while(_loc5_ < _loc3_)
         {
            _loc6_ = new AuctionLotInfo();
            _loc6_.decode(param1);
            _loc4_.push(_loc6_);
            _loc5_++;
         }
         AuctionDataManager.getInstance().onSnapshot(_loc2_,_loc4_);
      }
   }
}

