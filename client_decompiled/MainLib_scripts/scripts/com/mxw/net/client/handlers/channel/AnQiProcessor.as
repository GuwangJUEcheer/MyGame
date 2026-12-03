package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.AnQiDamageInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class AnQiProcessor extends AbstractProcessor
   {
      
      public function AnQiProcessor()
      {
         super();
      }
      
      private function action_AnQiStatus(param1:ByteArray) : void
      {
         var stage:int = 0;
         var level:int = 0;
         var master:int = 0;
         var open:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            stage = bytes.readInt();
            level = bytes.readInt();
            master = bytes.readInt();
            open = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onAnQi_updateStatus(stage,level,master,open);
         }
      }
      
      private function handleAnQiAction(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cmd = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 0:
               this.action_AnQiStatus(bytes);
               break;
            case 1:
               this.action_AnQiZhuFu(bytes);
               break;
            case 2:
               this.action_AnQiDamage(bytes);
               break;
            case 3:
               this.action_AnQiStageupResult(bytes);
         }
      }
      
      public function requestAnQi_SetOpenStatus(param1:Boolean) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         _loc2_.writeBoolean(param1);
         sendPacket(SendOpCodes.AN_QI,_loc2_);
      }
      
      public function requestAnQi_SpeedUp(param1:Boolean) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(2);
         _loc2_.writeBoolean(param1);
         sendPacket(SendOpCodes.AN_QI,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.AN_QI,this.handleAnQiAction)];
      }
      
      private function action_AnQiZhuFu(param1:ByteArray) : void
      {
         var zhufu:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            zhufu = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onAnQi_updateZhuFu(zhufu);
         }
      }
      
      private function action_AnQiDamage(param1:ByteArray) : void
      {
         var damage:AnQiDamageInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            damage = new AnQiDamageInfo();
            damage.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onAnQi_damageInfo(damage);
         }
      }
      
      public function requestAnQi_StageUp() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.AN_QI,_loc1_);
      }
      
      private function action_AnQiStageupResult(param1:ByteArray) : void
      {
         var result:int = 0;
         var useFake:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            result = bytes.readInt();
            useFake = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onAnQi_stageupResult(result,useFake);
         }
      }
   }
}

