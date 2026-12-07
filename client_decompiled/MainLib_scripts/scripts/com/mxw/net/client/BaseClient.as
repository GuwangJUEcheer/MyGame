package com.mxw.net.client
{
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import com.mxw.net.client.handlers.base.BaseProcessor;
   import com.mxw.uifl.controls.worldBoss.WorldBossWindow;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.Socket;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   import flash.utils.Endian;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class BaseClient
   {
      
      public static const VERSION:int = 79;
      
      private static const RECV_CHECK:Boolean = false;
      
      private static const RECV_CHECKSUM:Boolean = true;
      
      protected var isVersionChecked_:Boolean;
      
      protected var packetHandlers_:Dictionary;
      
      protected var packetLength_:int;
      
      protected var packetQueue_:Array = [];
      
      protected var buffer_:ByteArray;
      
      protected var listener_:IBaseClientListener;
      
      protected var host_:String;
      
      protected var isConnected_:Boolean;
      
      protected var seqId_:int = 1;
      
      protected var socket_:Socket;
      
      protected var baseProcessor_:BaseProcessor = new BaseProcessor();
      
      private var logger_:ILogger = Log.getLogger("BaseClient");
      
      protected var macAddress_:String = "";
      
      protected var packetBuffer_:ByteArray;
      
      protected var port_:int;
      
      public function BaseClient(param1:String, param2:int)
      {
         super();
         this.host_ = param1;
         this.port_ = param2;
         this.isConnected_ = false;
         this.packetHandlers_ = new Dictionary();
      }
      
      public function get port() : int
      {
         return this.port_;
      }
      
      protected function socketSecurityError(param1:SecurityErrorEvent) : void
      {
         this.disconnect();
      }
      
      public function get connected() : Boolean
      {
         return this.isConnected_;
      }
      
      protected function flipBuffer() : void
      {
         var _loc1_:int = this.buffer_.length - this.buffer_.position - this.packetLength_;
         var _loc2_:int = this.buffer_.position + this.packetLength_;
         this.buffer_.position = 0;
         this.buffer_.writeBytes(this.buffer_,_loc2_,_loc1_);
         this.buffer_.position = 0;
         this.buffer_.length = _loc1_;
         this.packetLength_ = 0;
      }
      
      protected function registerPacketHandlers() : void
      {
         this.addProcessors(this.getProcessors());
      }
      
      protected function getProcessors() : Array
      {
         var _loc1_:Array = [];
         _loc1_.push(this.baseProcessor_);
         return _loc1_;
      }
      
      public function get packetQueueSize() : int
      {
         return this.packetQueue_.length;
      }
      
      public function disconnect() : void
      {
         if(this.isConnected_)
         {
            this.socket_.removeEventListener(Event.CONNECT,this.socketConnectionEstablished);
            this.socket_.removeEventListener(Event.CLOSE,this.socketConnectionClosed);
            this.socket_.removeEventListener(IOErrorEvent.IO_ERROR,this.socketIOError);
            this.socket_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.socketSecurityError);
            this.socket_.removeEventListener(ProgressEvent.SOCKET_DATA,this.socketData);
            this.socket_.close();
            this.socket_ = null;
            this.isConnected_ = false;
         }
         if(this.baseListener)
         {
            this.baseListener.onConnectionLost();
         }
         this.deregisterPacketHandlers();
      }
      
      protected function configurateSocketEventHandlers() : void
      {
         this.socket_.addEventListener(Event.CONNECT,this.socketConnectionEstablished);
         this.socket_.addEventListener(Event.CLOSE,this.socketConnectionClosed);
         this.socket_.addEventListener(IOErrorEvent.IO_ERROR,this.socketIOError);
         this.socket_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.socketSecurityError);
         this.socket_.addEventListener(ProgressEvent.SOCKET_DATA,this.socketData);
      }
      
      protected function getCheckSum(param1:int, param2:ByteArray, param3:int = 0, param4:int = -1) : int
      {
         var _loc5_:int = 0;
         if(param4 < 0)
         {
            param4 = int(param2.length);
         }
         var _loc6_:CheckSumUtil = new CheckSumUtil();
         _loc6_.update(param2,param3,param4);
         _loc5_ = _loc6_.getValue();
         return _loc5_ * 31 + param1 & 0xFFFF;
      }
      
      protected function initSocket() : void
      {
         this.socket_ = new Socket();
         this.buffer_ = new ByteArray();
         this.buffer_.endian = Endian.LITTLE_ENDIAN;
         this.configurateSocketEventHandlers();
      }
      
      public function get baseListener() : IBaseClientListener
      {
         return this.listener_;
      }
      
      protected function socketConnectionEstablished(param1:Event) : void
      {
         this.isConnected_ = true;
         this.baseProcessor_.hello(this.macAddress);
         if(this.baseListener)
         {
            this.baseListener.onConnection();
         }
      }
      
      public function get host() : String
      {
         return this.host_;
      }
      
      protected function addProcessors(param1:Array) : void
      {
         var _loc2_:AbstractProcessor = null;
         var _loc3_:RegisterInfo = null;
         for each(_loc2_ in param1)
         {
            _loc2_.init(this.sendPacket,this.baseListener);
            for each(_loc3_ in _loc2_.getPacketHandlers())
            {
               if(_loc3_ != null)
               {
                  this.packetHandlers_[_loc3_.code] = _loc3_.handler;
               }
            }
         }
      }
      
      public function get macAddress() : String
      {
         return this.macAddress_;
      }
      
      protected function nextSeqId() : int
      {
         return this.seqId_++ & 0xFFFF;
      }
      
      protected function socketIOError(param1:IOErrorEvent) : void
      {
         this.disconnect();
      }
      
      protected function sendPacket(param1:int, param2:ByteArray) : void
      {
         var sid:int = 0;
         var checksum:int = 0;
         var opCode:int = param1;
         var packet:ByteArray = param2;
         if(!this.isConnected_)
         {
            this.logger_.error("client has been closed, this = {0}",this);
            return;
         }
         try
         {
            this.socket_.endian = Endian.BIG_ENDIAN;
            this.socket_.writeInt(packet.length + 2 + 2 + 2);
            sid = this.nextSeqId();
            this.socket_.writeShort(sid);
            this.socket_.endian = Endian.LITTLE_ENDIAN;
            this.socket_.writeShort(opCode);
            checksum = this.getCheckSum(sid,packet);
            CodecUtil.encodeBuffer(packet);
            this.socket_.writeBytes(packet,0,packet.length);
            this.socket_.endian = Endian.BIG_ENDIAN;
            this.socket_.writeShort(checksum);
            this.socket_.flush();
         }
         catch(e:Error)
         {
            logger_.error("socket write error: {0}",e);
            disconnect();
         }
      }
      
      protected function socketData(param1:ProgressEvent) : void
      {
         this.socket_.readBytes(this.buffer_,this.buffer_.length,this.socket_.bytesAvailable);
         while(true)
         {
            if(this.packetLength_ == 0 && this.buffer_.length >= 4)
            {
               this.buffer_.endian = Endian.BIG_ENDIAN;
               this.packetLength_ = this.buffer_.readInt();
               this.buffer_.endian = Endian.LITTLE_ENDIAN;
            }
            if(!(this.packetLength_ > 0 && this.buffer_.length - this.buffer_.position >= this.packetLength_))
            {
               break;
            }
            this.packetBuffer_.position = 0;
            this.packetBuffer_.length = 0;
            this.packetBuffer_.writeBytes(this.buffer_,this.buffer_.position,this.packetLength_);
            this.packetBuffer_.position = 0;
            this.flipBuffer();
            this.onPacket(this.packetBuffer_);
         }
      }
      
      protected function get tickmode() : Boolean
      {
         return false;
      }
      
      public function pollMessage() : Boolean
      {
         if(this.packetQueue_.length == 0)
         {
            return false;
         }
         var _loc1_:Array = this.packetQueue_.shift();
         var _loc2_:Function = _loc1_[0];
         var _loc3_:ByteArray = _loc1_[1];
         _loc2_.apply(_loc2_,[_loc3_]);
         return true;
      }
      
      public function set baseListener(param1:IBaseClientListener) : void
      {
         this.listener_ = param1;
      }
      
      protected function onPacket(param1:ByteArray) : void
      {
         var _loc3_:String = null;
         var _loc4_:* = 0;
         var _loc5_:* = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:Function = null;
         var _loc10_:ByteArray = null;
         if(RECV_CHECK)
         {
            _loc3_ = param1.endian;
            param1.endian = Endian.BIG_ENDIAN;
            _loc4_ = param1.readShort() & 0xFFFF;
            _loc5_ = param1.readShort() & 0xFFFF;
            param1.endian = _loc3_;
            CodecUtil.decodeBuffer(param1);
            _loc6_ = this.getCheckSum(_loc5_,param1,param1.position);
            if(_loc4_ != _loc6_)
            {
               this.logger_.error("packet error");
               this.disconnect();
               _loc7_ = "";
               _loc8_ = "checksum = " + _loc4_ + ", position = " + param1.position + ", sid = " + _loc5_ + ", len = " + param1.length + ", expected = " + _loc6_;
               return;
            }
         }
         else if(RECV_CHECKSUM)
         {
            _loc3_ = param1.endian;
            param1.endian = Endian.BIG_ENDIAN;
            _loc4_ = param1.readShort() & 0xFFFF;
            _loc5_ = param1.readShort() & 0xFFFF;
            param1.endian = _loc3_;
            _loc6_ = this.getCheckSum(_loc5_,param1,param1.position);
            if(_loc4_ != _loc6_)
            {
               this.logger_.error("packet error");
               this.disconnect();
               _loc7_ = "";
               _loc8_ = "checksum = " + _loc4_ + ", position = " + param1.position + ", sid = " + _loc5_ + ", len = " + param1.length + ", expected = " + _loc6_;
               return;
            }
         }
         var _loc2_:int = int(param1.readUnsignedShort());
         if(_loc2_ == 2341)
         {
            WorldBossWindow.DEBUG_NET_MARK = "RECV";
         }
         if(this.packetHandlers_[_loc2_])
         {
            _loc9_ = this.packetHandlers_[_loc2_];
            if(!this.tickmode)
            {
               _loc9_(param1);
            }
            else
            {
               _loc10_ = new ByteArray();
               _loc10_.endian = param1.endian;
               _loc10_.writeBytes(param1,0,param1.length);
               _loc10_.position = param1.position;
               this.packetQueue_.push([_loc9_,_loc10_]);
            }
         }
         else
         {
            if(_loc2_ == 2341)
            {
               WorldBossWindow.DEBUG_NET_MARK = "NO_HANDLER";
            }
            this.logger_.debug("no such handler, code = 0x{0}",_loc2_.toString(16));
         }
      }
      
      public function set macAddress(param1:String) : void
      {
         if(param1 == null)
         {
            throw new Error("mac == null");
         }
         this.macAddress_ = param1;
      }
      
      protected function removeProcessors(param1:Array) : void
      {
         var _loc2_:AbstractProcessor = null;
         var _loc3_:RegisterInfo = null;
         for each(_loc2_ in param1)
         {
            for each(_loc3_ in _loc2_.getPacketHandlers())
            {
               if(_loc3_ != null)
               {
                  delete this.packetHandlers_[_loc3_.code];
               }
            }
            _loc2_.destroy();
         }
      }
      
      protected function deregisterPacketHandlers() : void
      {
         this.removeProcessors(this.getProcessors());
      }
      
      protected function initParser() : void
      {
         this.packetBuffer_ = new ByteArray();
         this.packetBuffer_.endian = Endian.LITTLE_ENDIAN;
         this.packetLength_ = 0;
      }
      
      public function connect() : void
      {
         if(!this.isConnected_)
         {
            this.logger_.debug("begin init");
            this.initSocket();
            this.initParser();
            this.registerPacketHandlers();
            this.logger_.debug("begin connect {0}:{1}",this.host_,this.port_);
            this.socket_.connect(this.host_,this.port_);
            this.seqId_ = 1;
         }
      }
      
      protected function socketConnectionClosed(param1:Event) : void
      {
         this.isConnected_ = false;
         if(this.baseListener)
         {
            this.baseListener.onConnectionLost();
         }
      }
   }
}

