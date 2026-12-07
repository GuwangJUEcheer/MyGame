package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.uifl.controls.byakugan.ByakuganManager;
   import flash.utils.ByteArray;
   
   public class ByakuganProcessor extends AbstractProcessor
   {
      
      private static var _instance:ByakuganProcessor;
      
      public static const OPCODE:int = 2350;
      
      public static const STATUS:int = 0;
      
      public static const OPEN:int = 1;
      
      public static const FEED:int = 2;
      
      public function ByakuganProcessor()
      {
         super();
      }
      
      public static function getInstance() : ByakuganProcessor
      {
         if(_instance == null)
         {
            _instance = new ByakuganProcessor();
         }
         return _instance;
      }
      
      public function request(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(param1);
         sendPacket(OPCODE,_loc2_);
      }
      
      private function handleByakuganAction(param1:ByteArray) : void
      {
         var command:int = 0;
         var stage:int = 0;
         var count:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            command = int(bytes.readUnsignedByte());
            if(command == STATUS)
            {
               stage = bytes.readInt();
               count = bytes.readInt();
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(command == STATUS)
         {
            ByakuganManager.getInstance().onStatus(stage,count);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(OPCODE,this.handleByakuganAction)];
      }
   }
}

