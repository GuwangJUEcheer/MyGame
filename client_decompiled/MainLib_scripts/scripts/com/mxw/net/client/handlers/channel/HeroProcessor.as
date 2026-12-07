package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.pve.HeroEnterList;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class HeroProcessor extends AbstractProcessor
   {
      
      public function HeroProcessor()
      {
         super();
      }
      
      private function handleAction_enterList(param1:ByteArray) : void
      {
         var maxEnter:int = 0;
         var enters:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var list:HeroEnterList = null;
         var bytes:ByteArray = param1;
         try
         {
            maxEnter = bytes.readInt();
            enters = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               list = new HeroEnterList();
               list.decode(bytes);
               enters.push(list);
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
            channelListener.onHeroEnterInfo(maxEnter,enters);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.HERO_ACTION,this.handleHeroPacket)];
      }
      
      public function requestHeroPlayerInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.HERO_ACTION,_loc1_);
      }
      
      private function handleHeroPacket(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 0:
               this.handleAction_enterList(bytes);
         }
      }
      
      public function requestHeroEnter(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.HERO_ACTION,_loc2_);
      }
   }
}

