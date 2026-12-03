package com.mxw.app
{
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.Socket;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   import flash.utils.Endian;
   
   public class AppClient
   {
      
      protected static const RAND_TABLE:String = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ+";
      
      protected var version_:String = "1.0";
      
      protected var packetHandlers_:Dictionary;
      
      protected var packetLength_:int;
      
      protected var buffer_:ByteArray;
      
      protected var clientName_:String;
      
      protected var host_:String;
      
      protected var isConnected_:Boolean;
      
      protected var seqId_:int = 1;
      
      protected var socket_:Socket;
      
      protected var macAddress_:String = "";
      
      protected var key_:String = "";
      
      protected var hanlder_:IAppHandler;
      
      protected var isAuthed_:Boolean;
      
      protected var packetBuffer_:ByteArray;
      
      protected var port_:int;
      
      public function AppClient(param1:String, param2:int, param3:String = "")
      {
         super();
         this.host_ = param1;
         this.port_ = param2;
         this.isConnected_ = false;
         this.isAuthed_ = false;
         this.packetHandlers_ = new Dictionary();
         this.clientName = param3;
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
      
      protected function makeHash(param1:String) : uint
      {
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.endian = Endian.LITTLE_ENDIAN;
         _loc2_.writeUTFBytes(param1);
         var _loc3_:HashCalc = new HashCalc();
         return _loc3_.ComputeHash(_loc2_);
      }
      
      protected function configurateSocketEventHandlers() : void
      {
         this.socket_.addEventListener(Event.CONNECT,this.socketConnectionEstablished);
         this.socket_.addEventListener(Event.CLOSE,this.socketConnectionClosed);
         this.socket_.addEventListener(IOErrorEvent.IO_ERROR,this.socketIOError);
         this.socket_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.socketSecurityError);
         this.socket_.addEventListener(ProgressEvent.SOCKET_DATA,this.socketData);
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
         if(this.hanlder_)
         {
            this.hanlder_.onConnectionLost(this.clientName_);
         }
      }
      
      public function get macAddress() : String
      {
         return this.macAddress_;
      }
      
      protected function socketConnectionEstablished(param1:Event) : void
      {
         this.isConnected_ = true;
         this.isAuthed_ = false;
         this.register();
         if(this.appHandler)
         {
            this.appHandler.onConnectionEstablished(this.clientName);
         }
      }
      
      public function get host() : String
      {
         return this.host_;
      }
      
      protected function initSocket() : void
      {
         this.socket_ = new Socket();
         this.buffer_ = new ByteArray();
         this.buffer_.endian = Endian.LITTLE_ENDIAN;
         this.configurateSocketEventHandlers();
      }
      
      public function sendQuestStatusDaily(param1:int, param2:int, param3:Boolean) : void
      {
         this.sendQuestStatus("daily",param1,param2,param3);
      }
      
      protected function nextSeqId() : int
      {
         return this.seqId_++ & 0xFFFF;
      }
      
      protected function socketIOError(param1:IOErrorEvent) : void
      {
         this.disconnect();
      }
      
      protected function sendPacket(param1:ByteArray) : void
      {
         var packet:ByteArray = param1;
         if(!this.isConnected_)
         {
            return;
         }
         AppCodec.encodeBuffer(packet);
         try
         {
            this.socket_.endian = Endian.LITTLE_ENDIAN;
            this.socket_.writeInt(packet.length);
            this.socket_.endian = Endian.LITTLE_ENDIAN;
            this.socket_.writeBytes(packet,0,packet.length);
            this.socket_.flush();
         }
         catch(e:Error)
         {
            disconnect();
         }
      }
      
      protected function onRegister(param1:Array) : void
      {
         var _loc2_:String = param1[0];
         var _loc3_:uint = this.makeHash("__huoying__" + this.key_);
         if(_loc3_.toString() != _loc2_)
         {
            this.isAuthed_ = false;
            this.disconnect();
            return;
         }
         this.isAuthed_ = true;
         if(this.hanlder_)
         {
            this.hanlder_.onAuthSuccess(this.clientName);
         }
      }
      
      protected function register() : void
      {
         if(this.isAuthed_)
         {
            return;
         }
         this.key_ = this.randomString(32);
         var _loc1_:uint = this.makeHash(this.key_ + "__xuwaters__");
         var _loc2_:Array = [this.version_,this.key_,_loc1_];
         this.sendCommand("register",_loc2_);
      }
      
      protected function randomString(param1:int) : String
      {
         var _loc4_:int = 0;
         var _loc2_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc4_ = Math.floor(Math.random() * AppClient.RAND_TABLE.length);
            _loc2_ += RAND_TABLE.charAt(_loc4_);
            _loc3_++;
         }
         return _loc2_;
      }
      
      protected function socketData(param1:ProgressEvent) : void
      {
         this.socket_.readBytes(this.buffer_,this.buffer_.length,this.socket_.bytesAvailable);
         while(true)
         {
            if(this.packetLength_ == 0 && this.buffer_.length >= 4)
            {
               this.buffer_.endian = Endian.LITTLE_ENDIAN;
               this.packetLength_ = this.buffer_.readInt();
               this.buffer_.endian = Endian.LITTLE_ENDIAN;
               if(this.packetLength_ > 8 * 1024)
               {
                  this.disconnect();
                  break;
               }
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
      
      public function get authed() : Boolean
      {
         return this.isAuthed_;
      }
      
      public function set macAddress(param1:String) : void
      {
         if(param1 == null)
         {
            throw new Error("mac == null");
         }
         this.macAddress_ = param1;
      }
      
      protected function onPacket(param1:ByteArray) : void
      {
         var params:Array = null;
         var command:String = null;
         var cnt:int = 0;
         var i:int = 0;
         var content:String = null;
         var bytes:ByteArray = param1;
         try
         {
            AppCodec.decodeBuffer(bytes);
            params = [];
            command = bytes.readUTF();
            cnt = bytes.readShort();
            i = 0;
            while(i < cnt)
            {
               content = bytes.readUTF();
               params.push(content);
               i++;
            }
         }
         catch(e:Error)
         {
            disconnect();
            return;
         }
         if(!this.isAuthed_)
         {
            if(command == "register")
            {
               this.onRegister(params);
            }
            else
            {
               this.disconnect();
            }
         }
         else if(this.hanlder_)
         {
            this.hanlder_.onCommand(this.clientName,command,params);
         }
      }
      
      public function sendCommand(param1:String, param2:Array) : void
      {
         var _loc5_:String = null;
         var _loc3_:ByteArray = new ByteArray();
         _loc3_.endian = Endian.LITTLE_ENDIAN;
         _loc3_.writeUTF(param1);
         _loc3_.writeShort(param2.length);
         var _loc4_:int = 0;
         while(_loc4_ < param2.length)
         {
            _loc5_ = param2[_loc4_];
            _loc3_.writeUTF(_loc5_);
            _loc4_++;
         }
         this.sendPacket(_loc3_);
      }
      
      public function sendQuestStatus(param1:String, param2:int, param3:int, param4:Boolean) : void
      {
         var _loc5_:String = "当前环数：" + param2 + "\r\n";
         _loc5_ = _loc5_ + ("总共环数：" + param3 + "\r\n");
         _loc5_ = _loc5_ + ("" + (param4 ? "自动进行中" : "已经停止") + "\r\n");
         this.sendCommand("on_quest_info",[param1,_loc5_]);
      }
      
      protected function initParser() : void
      {
         this.packetBuffer_ = new ByteArray();
         this.packetBuffer_.endian = Endian.LITTLE_ENDIAN;
         this.packetLength_ = 0;
      }
      
      public function set appHandler(param1:IAppHandler) : void
      {
         this.hanlder_ = param1;
      }
      
      public function sendGameInfo(param1:String, param2:int, param3:String) : void
      {
         var _loc4_:Array = [param1,param2.toString(),param3];
         this.sendCommand("on_game_info",_loc4_);
      }
      
      public function get appHandler() : IAppHandler
      {
         return this.hanlder_;
      }
      
      public function connect() : void
      {
         if(!this.isConnected_)
         {
            this.initSocket();
            this.initParser();
            this.socket_.connect(this.host_,this.port_);
            this.seqId_ = 1;
         }
      }
      
      public function set clientName(param1:String) : void
      {
         if(param1 == null || param1.length == 0)
         {
            param1 = this.host + ":" + this.port;
         }
         this.clientName_ = param1;
      }
      
      public function sendQuestStatusWeekly(param1:int, param2:int, param3:Boolean) : void
      {
         this.sendQuestStatus("weekly",param1,param2,param3);
      }
      
      public function get clientName() : String
      {
         return this.clientName_;
      }
      
      protected function socketConnectionClosed(param1:Event) : void
      {
         this.isConnected_ = false;
         if(this.appHandler)
         {
            this.appHandler.onConnectionLost(this.clientName);
         }
      }
   }
}

