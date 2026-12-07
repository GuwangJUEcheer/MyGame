package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class OpenPvpProcessor extends AbstractProcessor
   {
      
      public function OpenPvpProcessor()
      {
         super();
      }
      
      private function action_equipCrash(param1:ByteArray) : void
      {
         var list:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var itemid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            list = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               itemid = bytes.readInt();
               list.push(itemid);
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
            channelListener.onOpenPvp_equipCrash(list);
         }
      }
      
      public function requestOpenPvp_changeMode(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.OPEN_PVP_ACTION,_loc2_);
      }
      
      private function action_stopProtected(param1:ByteArray) : void
      {
         var charId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_stopProtected(charId);
         }
      }
      
      private function action_removeDefencePlayer(param1:ByteArray) : void
      {
         var defCharId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            defCharId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_removeDefencePlayer(defCharId);
         }
      }
      
      private function action_flagwarStartUnprotected(param1:ByteArray) : void
      {
         var charid:int = 0;
         var timeEnd:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charid = bytes.readInt();
            timeEnd = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_flagwarStartUnprotected(charid,timeEnd);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.OPEN_PVP_ACTION,this.handleOpenPvpAction)];
      }
      
      private function action_startHangProtect(param1:ByteArray) : void
      {
         var charId:int = 0;
         var time:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            time = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_startHangProtected(charId,time);
         }
      }
      
      private function action_updateMode(param1:ByteArray) : void
      {
         var charId:int = 0;
         var mode:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            mode = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_updateMode(charId,mode);
         }
      }
      
      private function handleOpenPvpAction(param1:ByteArray) : void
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
               this.action_startProtected(bytes);
               break;
            case 1:
               this.action_stopProtected(bytes);
               break;
            case 2:
               this.action_updateMode(bytes);
               break;
            case 3:
               this.action_addDefencePlayer(bytes);
               break;
            case 4:
               this.action_removeDefencePlayer(bytes);
               break;
            case 5:
               this.action_startHangProtect(bytes);
               break;
            case 6:
               this.action_stopHangProtect(bytes);
               break;
            case 7:
               this.action_updateShenQiStat(bytes);
               break;
            case 8:
               this.action_warfieldClock(bytes);
               break;
            case 9:
               this.action_warfieldStat(bytes);
               break;
            case 10:
               this.action_equipCrash(bytes);
               break;
            case 11:
               this.action_warfieldEnterBuff(bytes);
               break;
            case 12:
               this.action_warfieldEnterEffect(bytes);
               break;
            case 13:
               this.action_flagwarStartUnprotected(bytes);
               break;
            case 14:
               this.action_flagwarStopUnprotected(bytes);
         }
      }
      
      private function action_warfieldStat(param1:ByteArray) : void
      {
         var mode:int = 0;
         var owner:String = null;
         var timeToLive:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            mode = bytes.readInt();
            owner = bytes.readUTF();
            timeToLive = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_warfieldStat(mode,owner,timeToLive);
         }
      }
      
      private function action_warfieldEnterBuff(param1:ByteArray) : void
      {
         var buffEndTime:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            buffEndTime = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_warfieldEnterBuff(buffEndTime);
         }
      }
      
      private function action_stopHangProtect(param1:ByteArray) : void
      {
         var charId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_stopHangProtected(charId);
         }
      }
      
      private function action_startProtected(param1:ByteArray) : void
      {
         var charId:int = 0;
         var enemy:String = null;
         var time:int = 0;
         var totalTime:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charId = bytes.readInt();
            enemy = bytes.readUTF();
            time = bytes.readInt();
            totalTime = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_startProtected(charId,enemy,time,totalTime);
         }
      }
      
      private function action_flagwarStopUnprotected(param1:ByteArray) : void
      {
         var charid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_flagwarStopUnprotected(charid);
         }
      }
      
      private function action_addDefencePlayer(param1:ByteArray) : void
      {
         var defCharId:int = 0;
         var time:int = 0;
         var totalTime:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            defCharId = bytes.readInt();
            time = bytes.readInt();
            totalTime = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_addDefencePlayer(defCharId,time,totalTime);
         }
      }
      
      private function action_warfieldClock(param1:ByteArray) : void
      {
         var timeToLive:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            timeToLive = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_warfieldClock(timeToLive);
         }
      }
      
      private function action_updateShenQiStat(param1:ByteArray) : void
      {
         var charid:int = 0;
         var shenqiList:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var itemid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charid = bytes.readInt();
            shenqiList = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               itemid = bytes.readInt();
               shenqiList.push(itemid);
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
            channelListener.onOpenPvp_updateShenQiStat(charid,shenqiList);
         }
      }
      
      private function action_warfieldEnterEffect(param1:ByteArray) : void
      {
         var charid:int = 0;
         var valid:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            charid = bytes.readInt();
            valid = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onOpenPvp_warfieldEnterCardEffect(charid,valid);
         }
      }
   }
}

