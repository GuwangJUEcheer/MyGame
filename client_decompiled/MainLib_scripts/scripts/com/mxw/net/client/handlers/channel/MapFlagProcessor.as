package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.flag.MapFlagInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class MapFlagProcessor extends AbstractProcessor
   {
      
      public function MapFlagProcessor()
      {
         super();
      }
      
      private function actionSpawnMapFlag(param1:ByteArray) : void
      {
         var flagOid:int = 0;
         var flag:MapFlagInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            flagOid = bytes.readInt();
            flag = new MapFlagInfo();
            flag.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_spawnFlag(flagOid,flag);
         }
      }
      
      private function actionDestroyMapFlag(param1:ByteArray) : void
      {
         var oid:int = 0;
         var animation:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            oid = bytes.readInt();
            animation = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_destroyFlag(oid,animation);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.MAP_FLAG_ACTION,this.handleMapFlagAction)];
      }
      
      private function actionChangeMapFlagHp(param1:ByteArray) : void
      {
         var mapid:int = 0;
         var flagOid:int = 0;
         var hp:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            mapid = bytes.readInt();
            flagOid = bytes.readInt();
            hp = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_changeFlagHp(mapid,flagOid,hp);
         }
      }
      
      private function actionStartFlagBuff(param1:ByteArray) : void
      {
         var mapid:int = 0;
         var flag_level:int = 0;
         var flag_style:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            mapid = bytes.readInt();
            flag_level = bytes.readInt();
            flag_style = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_startFlagBuff(mapid,flag_level,flag_style);
         }
      }
      
      private function actionAddMapFlagToPanel(param1:ByteArray) : void
      {
         var flag:MapFlagInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            flag = new MapFlagInfo();
            flag.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_addFlagToPanel(flag);
         }
      }
      
      public function requestQueryMapFlagList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.MAP_FLAG_ACTION,_loc1_);
      }
      
      private function actionMapFlagList(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var flaglist:Array = null;
         var i:int = 0;
         var flag:MapFlagInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            cnt = bytes.readInt();
            flaglist = new Array();
            i = 0;
            while(i < cnt)
            {
               flag = new MapFlagInfo();
               flag.decode(bytes);
               flaglist.push(flag);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_flagList(flaglist);
         }
      }
      
      public function requestDamageMapFlag(param1:FlagDamageInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.MAP_FLAG_ACTION,_loc2_);
      }
      
      private function actionDamageMapFlag(param1:ByteArray) : void
      {
         var damageInfo:FlagDamageInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            damageInfo = new FlagDamageInfo();
            damageInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_damageFlag(damageInfo);
         }
      }
      
      public function requestCureMapFlag(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.MAP_FLAG_ACTION,_loc2_);
      }
      
      private function actionWarStartTime(param1:ByteArray) : void
      {
         var time:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            time = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_updateWarStartTime(time);
         }
      }
      
      protected function handleMapFlagAction(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readByte();
         switch(_loc2_)
         {
            case 0:
               this.actionMapFlagList(param1);
               break;
            case 1:
               this.actionSpawnMapFlag(param1);
               break;
            case 2:
               this.actionDestroyMapFlag(param1);
               break;
            case 3:
               this.actionDamageMapFlag(param1);
               break;
            case 4:
               this.actionChangeMapFlagHp(param1);
               break;
            case 5:
               this.actionAddMapFlagToPanel(param1);
               break;
            case 6:
               this.actionStartFlagBuff(param1);
               break;
            case 7:
               this.actionStopFlagBuff(param1);
               break;
            case 8:
               this.actionWarStartTime(param1);
         }
      }
      
      private function actionStopFlagBuff(param1:ByteArray) : void
      {
         var mapid:int = 0;
         var flag_level:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            mapid = bytes.readInt();
            flag_level = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onFlag_stopFlagBuff(mapid,flag_level);
         }
      }
      
      public function requestAddMapFlag(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.MAP_FLAG_ACTION,_loc2_);
      }
   }
}

