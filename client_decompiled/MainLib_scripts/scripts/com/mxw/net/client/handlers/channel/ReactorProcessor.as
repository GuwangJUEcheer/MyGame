package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.reactor.ReactorInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public final class ReactorProcessor extends AbstractProcessor
   {
      
      public function ReactorProcessor()
      {
         super();
      }
      
      private function reactorSpawnHandler(param1:ByteArray) : void
      {
         var reactorInfo:ReactorInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            reactorInfo = new ReactorInfo();
            reactorInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onReactorSpawn(reactorInfo);
         }
      }
      
      public function requestTouchReactor(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getTouchReactorRequestPacket(param1);
         sendPacket(SendOpCodes.TOUCH_REACTOR,_loc2_);
      }
      
      public function requestDamageReactor(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getDamageReactorRequestPacket(param1,param2,param3);
         sendPacket(SendOpCodes.DAMAGE_REACTOR,_loc4_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.REACTOR_HIT,this.reactorHitHandler),new RegisterInfo(ReceiveOpCodes.REACTOR_SPAWN,this.reactorSpawnHandler),new RegisterInfo(ReceiveOpCodes.REACTOR_DESTROY,this.reactorDestroyHandler)];
      }
      
      private function reactorHitHandler(param1:ByteArray) : void
      {
         var reactorInfo:ReactorInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            reactorInfo = new ReactorInfo();
            reactorInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onReactorHit(reactorInfo);
         }
      }
      
      private function reactorDestroyHandler(param1:ByteArray) : void
      {
         var reactorInfo:ReactorInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            reactorInfo = new ReactorInfo();
            reactorInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onReactorDestroy(reactorInfo);
         }
      }
   }
}

