package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class BanghuiBossProcessor extends AbstractProcessor
   {
      
      public function BanghuiBossProcessor()
      {
         super();
      }
      
      private function action_ShowRoundPrize(param1:ByteArray) : void
      {
         var passTime:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            passTime = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBangHuiBoss_showRoundPrize(passTime);
         }
      }
      
      private function action_UpdateBossStat(param1:ByteArray) : void
      {
         var secondsRemain:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            secondsRemain = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBangHuiBoss_udpateStat(secondsRemain);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.BANGHUI_BOSS,this.handleBanghuiBoss)];
      }
      
      private function handleBanghuiBoss(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cmd = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 0:
               this.action_UpdateBossTime(bytes);
               break;
            case 1:
               this.action_UpdateBossStat(bytes);
               break;
            case 2:
               this.action_ShowBossPrize(bytes);
               break;
            case 3:
               this.action_ShowRoundPrize(bytes);
         }
      }
      
      private function action_UpdateBossTime(param1:ByteArray) : void
      {
         var day:int = 0;
         var seconds:int = 0;
         var boss_set_cnt:int = 0;
         var _cnt:int = 0;
         var timeIndex:Array = null;
         var i:int = 0;
         var index:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            day = bytes.readInt();
            seconds = bytes.readInt();
            boss_set_cnt = bytes.readInt();
            _cnt = bytes.readInt();
            timeIndex = [];
            i = 0;
            while(i < _cnt)
            {
               index = bytes.readInt();
               timeIndex.push(index);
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
            channelListener.onBangHuiBoss_updateTime(day,seconds,boss_set_cnt,timeIndex);
         }
      }
      
      private function action_ShowBossPrize(param1:ByteArray) : void
      {
         var prizeYueli:int = 0;
         var prizeZq:int = 0;
         var damage:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            prizeYueli = bytes.readInt();
            prizeZq = bytes.readInt();
            damage = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBangHuiBoss_showPrize(prizeYueli,prizeZq,damage);
         }
      }
   }
}

