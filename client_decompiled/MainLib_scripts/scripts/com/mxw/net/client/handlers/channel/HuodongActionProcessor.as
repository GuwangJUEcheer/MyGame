package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.HuoDongInfo;
   import com.mxw.data.boss.BossTime;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class HuodongActionProcessor extends AbstractProcessor
   {
      
      public function HuodongActionProcessor()
      {
         super();
      }
      
      private function onCzHuodong_updateData(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onCzHuodong_updateData(param1);
         }
      }
      
      private function onCzHuodong_updateWildcardStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onCzHuodong_updateWildcardStatus(param1);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.HUODONG_ACTION,this.handleHuodongAction),new RegisterInfo(ReceiveOpCodes.CZHUODONG,this.handleCzHuodongAction),new RegisterInfo(ReceiveOpCodes.XIUXING,this.handleXiuXingAction)];
      }
      
      private function onXianFa_updateStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onXianFa_updateStatus(param1);
         }
      }
      
      private function requestCzHuodong_common(param1:int, param2:Object) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         sendPacket(SendOpCodes.CZHUODONG,_loc3_);
      }
      
      private function requestXiuXing_common(param1:int, param2:Object) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         sendPacket(SendOpCodes.XIUXING,_loc3_);
      }
      
      private function onCzHuodong_updateFCStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onCzHuodong_updateFCStatus(param1);
         }
      }
      
      private function onCzHuodong_updateStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onCzHuodong_updateStatus(param1);
         }
      }
      
      private function onXiuXing_updateStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onXiuXing_updateStatus(param1);
         }
      }
      
      private function onYueLi_updateStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onYueLi_updateStatus(param1);
         }
      }
      
      private function handleHuodongAction(param1:ByteArray) : void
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
               this.action_activeHuoDongList(bytes);
               break;
            case 1:
               this.action_todayHuoDongMobs(bytes);
               break;
            case 2:
               this.action_todayBossTimeList(bytes);
         }
      }
      
      private function onCzHuodong_updateXfStatus(param1:Object) : void
      {
         if(channelListener)
         {
            channelListener.onCzHuodong_updateXfStatus(param1);
         }
      }
      
      public function requestCzHuodong_gainFC() : void
      {
         this.requestCzHuodong_common(4,{});
      }
      
      private function handleCzHuodongAction(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var params:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            cmd = bytes.readInt();
            params = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 1:
               this.onCzHuodong_updateStatus(params);
               break;
            case 2:
               this.onCzHuodong_updateData(params);
               break;
            case 3:
               this.onCzHuodong_updateXfStatus(params);
               break;
            case 4:
               this.onCzHuodong_updateFCStatus(params);
               break;
            case 5:
               this.onCzHuodong_updateWildcardStatus(params);
         }
      }
      
      public function requestCzHuodong_gain(param1:String, param2:String, param3:int) : void
      {
         var _loc4_:Object = {
            "huodongId":param1,
            "type":param2,
            "gainId":param3
         };
         this.requestCzHuodong_common(1,_loc4_);
      }
      
      public function requestHuodong_activeHuodong() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.HUODONG_ACTION,_loc1_);
      }
      
      private function action_todayHuoDongMobs(param1:ByteArray) : void
      {
         var list:Array = null;
         var n:int = 0;
         var i:int = 0;
         var mobid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            list = new Array();
            n = bytes.readInt();
            i = 0;
            while(i < n)
            {
               mobid = bytes.readInt();
               list.push(mobid);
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
            channelListener.onHuodong_todayMobs(list);
         }
      }
      
      public function requestXiuXing_answerQuestion(param1:int) : void
      {
         var _loc2_:Object = {"selection":param1};
         this.requestXiuXing_common(1,_loc2_);
      }
      
      public function requestYueLi_buy() : void
      {
         var _loc1_:Object = {};
         this.requestXiuXing_common(102,_loc1_);
      }
      
      public function requestCzHuodong_gainWildcard(param1:String, param2:String, param3:int) : void
      {
         var _loc4_:Object = {
            "huodongId":param1,
            "type":param2,
            "gainId":param3
         };
         this.requestCzHuodong_common(5,_loc4_);
      }
      
      public function requestCzHuodong_gainXf(param1:String, param2:int) : void
      {
         var _loc3_:Object = {
            "type":param1,
            "gainId":param2
         };
         this.requestCzHuodong_common(3,_loc3_);
      }
      
      public function requestXianFa_buy() : void
      {
         var _loc1_:Object = {};
         this.requestXiuXing_common(101,_loc1_);
      }
      
      private function action_todayBossTimeList(param1:ByteArray) : void
      {
         var list:Array = null;
         var n:int = 0;
         var i:int = 0;
         var boss:BossTime = null;
         var bytes:ByteArray = param1;
         try
         {
            list = new Array();
            n = bytes.readInt();
            i = 0;
            while(i < n)
            {
               boss = new BossTime();
               boss.desc = bytes.readUTF();
               boss.time = bytes.readInt();
               list.push(boss);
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
            channelListener.onHuodong_todayBossTimes(list);
         }
      }
      
      private function action_activeHuoDongList(param1:ByteArray) : void
      {
         var list:Array = null;
         var n:int = 0;
         var i:int = 0;
         var info:HuoDongInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            list = new Array();
            n = bytes.readInt();
            i = 0;
            while(i < n)
            {
               info = new HuoDongInfo();
               info.huodongType = bytes.readInt();
               info.huodongValue = bytes.readInt();
               list.push(info);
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
            channelListener.onHuodong_activeList(list);
         }
      }
      
      public function requestXiuXing_clearCooldown() : void
      {
         var _loc1_:Object = {};
         this.requestXiuXing_common(2,_loc1_);
      }
      
      public function requestCzHuodong_updateStatus() : void
      {
         this.requestCzHuodong_common(2,{});
      }
      
      private function handleXiuXingAction(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var params:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            cmd = bytes.readInt();
            params = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 1:
               this.onXiuXing_updateStatus(params);
               break;
            case 101:
               this.onXianFa_updateStatus(params);
               break;
            case 102:
               this.onYueLi_updateStatus(params);
         }
      }
   }
}

