package com.mxw.net.client.handlers
{
   import com.mxw.net.client.IBaseClientListener;
   import com.mxw.net.client.IChannelClientListener;
   import com.mxw.net.client.ILoginClientListener;
   import flash.utils.ByteArray;
   
   public class AbstractProcessor
   {
      
      protected var sendSocket_:Function = null;
      
      protected var listener_:IBaseClientListener = null;
      
      public function AbstractProcessor()
      {
         super();
      }
      
      public function getPacketHandlers() : Array
      {
         throw new Error("not implemented");
      }
      
      protected function reportDecodingError(param1:Error) : void
      {
         if(this.listener_)
         {
            this.listener_.onDecodingError(param1);
         }
      }
      
      public function init(param1:Function, param2:IBaseClientListener) : void
      {
         this.sendSocket_ = param1;
         this.listener_ = param2;
      }
      
      protected function get channelListener() : IChannelClientListener
      {
         return this.listener_ as IChannelClientListener;
      }
      
      public function destroy() : void
      {
         this.sendSocket_ = null;
         this.listener_ = null;
      }
      
      protected function get loginListener() : ILoginClientListener
      {
         return this.listener_ as ILoginClientListener;
      }
      
      protected function sendPacket(param1:int, param2:ByteArray) : void
      {
         if(this.sendSocket_ != null)
         {
            this.sendSocket_(param1,param2);
         }
      }
   }
}

