package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.uifl.controls.sage.SageManager;
   import flash.utils.ByteArray;
   
   public class SageProcessor extends AbstractProcessor
   {
      
      private static var _instance:SageProcessor;
      
      public static const OPCODE:int = 2351;
      
      public static const STATUS:int = 0;
      
      public static const LEVEL_UP:int = 1;
      
      public static const ABSORB:int = 2;
      
      public static const TOGGLE:int = 3;
      
      public static const ART:int = 4;
      
      private static const ATTRIBUTE_COUNT:int = 8;
      
      public function SageProcessor()
      {
         super();
      }
      
      public static function getInstance() : SageProcessor
      {
         if(_instance == null)
         {
            _instance = new SageProcessor();
         }
         return _instance;
      }
      
      public function request(param1:int, param2:int = 0) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(param1);
         if(param1 == ART)
         {
            _loc3_.writeInt(param2);
         }
         sendPacket(OPCODE,_loc3_);
      }
      
      private function handleSageAction(param1:ByteArray) : void
      {
         var command:int = 0;
         var status:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            command = int(bytes.readUnsignedByte());
            if(command == STATUS)
            {
               status = this.readStatus(bytes);
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(status != null)
         {
            SageManager.getInstance().onStatus(status);
         }
      }
      
      private function readStatus(param1:ByteArray) : Object
      {
         var _loc2_:Object = {};
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc2_.level = param1.readInt();
         _loc2_.levelName = param1.readUTF();
         _loc2_.refines = param1.readInt();
         _loc2_.energy = param1.readInt();
         _loc2_.energyCap = param1.readInt();
         _loc2_.active = param1.readInt() != 0;
         _loc2_.nextCost = param1.readInt();
         _loc2_.absorbCost = param1.readInt();
         _loc2_.absorbGain = param1.readInt();
         _loc2_.artCost = param1.readInt();
         _loc2_.multiplier = param1.readInt();
         _loc2_.bonus = [];
         _loc3_ = 0;
         while(_loc3_ < ATTRIBUTE_COUNT)
         {
            _loc2_.bonus.push(param1.readInt());
            _loc3_++;
         }
         _loc4_ = param1.readInt();
         _loc2_.arts = [];
         _loc3_ = 0;
         while(_loc3_ < _loc4_)
         {
            _loc2_.arts.push({
               "id":param1.readInt(),
               "upgraded":param1.readInt() != 0,
               "name":param1.readUTF()
            });
            _loc3_++;
         }
         return _loc2_;
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(OPCODE,this.handleSageAction)];
      }
   }
}

