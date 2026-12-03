package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.npc.NPCTalkAcceptDecline;
   import com.mxw.data.npc.NPCTalkJobTransfer;
   import com.mxw.data.npc.NPCTalkMessage;
   import com.mxw.data.npc.NPCTalkNumber;
   import com.mxw.data.npc.NPCTalkSelection;
   import com.mxw.data.npc.NPCTalkStyle;
   import com.mxw.data.npc.NPCTalkText;
   import com.mxw.data.npc.NPCTalkType;
   import com.mxw.data.npc.NPCTalkYesNo;
   import com.mxw.data.npc.cmd.NPCTalkCommand;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.net.utils.ObjectUtil;
   import flash.utils.ByteArray;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public final class NPCTalkProcessor extends AbstractProcessor
   {
      
      private var logger_:ILogger = Log.getLogger("NPCTalkProcessor");
      
      public function NPCTalkProcessor()
      {
         super();
      }
      
      protected function handleNPCTalkExPacket(param1:ByteArray) : void
      {
         var npcId:int = 0;
         var text:String = null;
         var data:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            npcId = bytes.readInt();
            text = bytes.readUTF();
            data = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onNPCTalkGeneral(npcId,text,data);
         }
      }
      
      public function requestNPCMoreTalk(param1:NPCTalkCommand) : void
      {
         this.logger_.debug("more talk: {0}",ObjectUtil.toString(param1));
         var _loc2_:ByteArray = PacketCreator.getNPCMoreTalkRequestPacket(param1);
         sendPacket(SendOpCodes.NPC_TALK_MORE,_loc2_);
      }
      
      public function requestNPCMoreTalkEx(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.NPC_TALK_MORE_EX,_loc3_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.NPC_TALK,this.handleNPCTalkPacket),new RegisterInfo(ReceiveOpCodes.NPC_TALK_EX,this.handleNPCTalkExPacket)];
      }
      
      protected function handleNPCTalkPacket(param1:ByteArray) : void
      {
         var callback:Function;
         var params:Array;
         var msgType:int = 0;
         var style:NPCTalkStyle = null;
         var num:NPCTalkNumber = null;
         var txt:NPCTalkText = null;
         var msg:NPCTalkMessage = null;
         var yesno:NPCTalkYesNo = null;
         var selection:NPCTalkSelection = null;
         var acc:NPCTalkAcceptDecline = null;
         var jobTrans:NPCTalkJobTransfer = null;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleNPCTalkPacket");
         callback = null;
         params = [];
         try
         {
            msgType = int(bytes.readUnsignedByte());
            this.logger_.debug(" msgType = {0}",msgType);
            if(NPCTalkType.STYLE == msgType)
            {
               style = new NPCTalkStyle();
               style.decode(bytes);
               if(channelListener)
               {
                  callback = channelListener.onNPCTalkStyle;
                  params.push(style);
               }
            }
            else if(NPCTalkType.NUMBER == msgType)
            {
               num = new NPCTalkNumber();
               num.decode(bytes);
               if(channelListener)
               {
                  callback = channelListener.onNPCTalkNum;
                  params.push(num);
               }
            }
            else if(NPCTalkType.TEXT == msgType)
            {
               txt = new NPCTalkText();
               txt.decode(bytes);
               if(channelListener)
               {
                  callback = channelListener.onNPCTalkText;
                  params.push(txt);
               }
            }
            else if(NPCTalkType.MESSAGE == msgType)
            {
               msg = new NPCTalkMessage();
               msg.decode(bytes);
               if(channelListener)
               {
                  callback = channelListener.onNPCTalkMessage;
                  params.push(msg);
               }
            }
            else if(NPCTalkType.YES_NO == msgType)
            {
               yesno = new NPCTalkYesNo();
               yesno.decode(bytes);
               if(channelListener)
               {
                  callback = channelListener.onNPCTalkYesNo;
                  params.push(yesno);
               }
            }
            else if(NPCTalkType.SELECTION == msgType)
            {
               selection = new NPCTalkSelection();
               selection.decode(bytes);
               if(channelListener)
               {
                  callback = channelListener.onNPCTalkSelection;
                  params.push(selection);
               }
            }
            else if(NPCTalkType.ACCEPT_DECLINE == msgType)
            {
               acc = new NPCTalkAcceptDecline();
               acc.decode(bytes);
               if(channelListener)
               {
                  callback = channelListener.onNPCTalkAcceptDecline;
                  params.push(acc);
               }
            }
            else if(NPCTalkType.JOB_TRANSFER == msgType)
            {
               jobTrans = new NPCTalkJobTransfer();
               jobTrans.decode(bytes);
               if(channelListener)
               {
                  callback = channelListener.onNPCTalkJobTransfer;
                  params.push(jobTrans);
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
            this.logger_.debug("msg = {0}",ObjectUtil.toString(params));
            callback.apply(channelListener,params);
         }
      }
      
      public function requestNPCTalk(param1:int) : void
      {
         this.logger_.debug("talk: oid = {0}",param1);
         var _loc2_:ByteArray = PacketCreator.getNPCTalkRequestPacket(param1);
         sendPacket(SendOpCodes.NPC_TALK,_loc2_);
      }
   }
}

