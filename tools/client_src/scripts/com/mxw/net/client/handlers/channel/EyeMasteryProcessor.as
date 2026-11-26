package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.uifl.controls.jingMai.EyeMasteryPanel;
   import flash.utils.ByteArray;

   /** Receives what the 三大瞳术掌握 page shows beyond the stage bars: 闪避, 暴击 and the 精魄 eaten past the full bar. */
   public class EyeMasteryProcessor extends AbstractProcessor
   {

      public static const OPCODE:int = 2352;

      private static var _instance:EyeMasteryProcessor;

      public function EyeMasteryProcessor()
      {
         super();
      }

      public static function getInstance() : EyeMasteryProcessor
      {
         if(_instance == null)
         {
            _instance = new EyeMasteryProcessor();
         }
         return _instance;
      }

      private function handleEyeMasteryAction(param1:ByteArray) : void
      {
         var status:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            bytes.readUnsignedByte();
            status = {};
            status.evasion = bytes.readInt();
            status.critical = bytes.readInt();
            status.eaten = bytes.readInt();
            status.limit = bytes.readInt();
            status.attack = bytes.readInt();
            status.defence = bytes.readInt();
            status.life = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         EyeMasteryPanel.onStatus(status);
      }

      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(OPCODE,this.handleEyeMasteryAction)];
      }
   }
}
