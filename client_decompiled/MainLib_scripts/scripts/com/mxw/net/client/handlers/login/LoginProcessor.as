package com.mxw.net.client.handlers.login
{
   import com.mxw.data.CharacterCreateInfo;
   import com.mxw.data.CharacterEntry;
   import com.mxw.data.CharacterEntryList;
   import com.mxw.data.ServerList;
   import com.mxw.data.utils.InetAddress;
   import com.mxw.data.utils.StringCodec;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.events.TimerEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.utils.ByteArray;
   import flash.utils.Timer;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public final class LoginProcessor extends AbstractProcessor
   {
      
      private static const LAUNCH_AUTH_REFRESH_PATH:String = "__launcher/refresh-auth";
      
      private static const LAUNCH_AUTH_TIMEOUT_MS:int = 12000;
      
      private var logger_:ILogger = Log.getLogger("LoginProcessor");
      
      private var launchAuthLoader_:URLLoader;
      
      private var launchAuthTimer_:Timer;
      
      private var pendingLaunchParams_:Object;
      
      public function LoginProcessor()
      {
         super();
      }
      
      protected function handlerActivateQueryResult(param1:ByteArray) : void
      {
         var action:int = 0;
         var result:Boolean = false;
         var msg:String = null;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
            result = bytes.readBoolean();
            msg = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onActivateQueryResult(result,msg);
         }
      }
      
      protected function handleDeleteChar(param1:ByteArray) : void
      {
         var deleted:Boolean;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleDeleteChar");
         deleted = false;
         try
         {
            deleted = bytes.readInt() == 1;
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onDeleteChar(deleted);
         }
      }
      
      protected function handleGenderChangedPacket(param1:ByteArray) : void
      {
         var str:StringCodec = null;
         var accountName:String = null;
         var gender:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            str = new StringCodec();
            str.decode(bytes);
            accountName = str.value;
            gender = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onGenderChanged(accountName,gender);
         }
      }
      
      public function requestServerStatus() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         sendPacket(SendOpCodes.SERVERSTATUS_REQUEST,_loc1_);
      }
      
      public function requestCreateCharacter(param1:CharacterCreateInfo) : void
      {
         this.logger_.debug("requestCreateCharacter");
         var _loc2_:ByteArray = PacketCreator.getCreateCharacterRequestPacket(param1);
         sendPacket(SendOpCodes.CREATE_CHAR,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.LOGIN_STATUS,this.handleLoginStatusPacket),new RegisterInfo(ReceiveOpCodes.SERVERLIST,this.handleServerListPacket),new RegisterInfo(ReceiveOpCodes.SERVERSTATUS,this.handleServerStatusPacket),new RegisterInfo(ReceiveOpCodes.CHARLIST,this.handleCharacterListPacket),new RegisterInfo(ReceiveOpCodes.SERVER_IP,this.handleServerIpPacket),new RegisterInfo(ReceiveOpCodes.ADD_NEW_CHAR_ENTRY,this.handleAddNewCharacterEntryPacket),new RegisterInfo(ReceiveOpCodes.CHOOSE_GENDER,this.handleChooseGenderPacket),new RegisterInfo(ReceiveOpCodes.GENDER_SET,this.handleGenderChangedPacket),new RegisterInfo(ReceiveOpCodes.DELETE_CHAR,this.handleDeleteChar),new RegisterInfo(ReceiveOpCodes.SELECT_CHAR,this.handleSelectChar),new RegisterInfo(ReceiveOpCodes.GENERATED_CHAR_NAME,this.handleGeneratedCharName),new RegisterInfo(ReceiveOpCodes.ACTIVATE_QUERY_RESULT,this.handlerActivateQueryResult)];
      }
      
      protected function handleChooseGenderPacket(param1:ByteArray) : void
      {
         var str:StringCodec = null;
         var accountName:String = null;
         var bytes:ByteArray = param1;
         try
         {
            str = new StringCodec();
            str.decode(bytes);
            accountName = str.value;
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onChooseGender(accountName);
         }
      }
      
      public function login(param1:String, param2:String, param3:int) : void
      {
         this.logger_.debug("login, name = {0}",param1);
         var _loc4_:ByteArray = PacketCreator.getLoginPacket(param1,param2,param3);
         sendPacket(SendOpCodes.LOGIN_PASSWORD,_loc4_);
      }
      
      public function requestGenerateCharName(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(param1);
         sendPacket(SendOpCodes.GENERATE_CHAR_NAME,_loc2_);
      }
      
      protected function handleCharacterListPacket(param1:ByteArray) : void
      {
         var charList:CharacterEntryList = null;
         var maxChars:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            charList = new CharacterEntryList();
            charList.decode(bytes);
            maxChars = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onCharacterList(charList,maxChars);
         }
      }
      
      public function requestQueryActivation(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.ACTIVATE_QUERY,_loc2_);
      }
      
      public function requestDeleteChar(param1:int, param2:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getDeleteCharPacket(param1,param2);
         sendPacket(SendOpCodes.DELETE_CHAR,_loc3_);
      }
      
      protected function handleServerListPacket(param1:ByteArray) : void
      {
         var svrList:ServerList;
         var bytes:ByteArray = param1;
         var serverId:int = int(bytes.readUnsignedByte());
         if(serverId == 255)
         {
            if(loginListener)
            {
               loginListener.onServerListEnd();
            }
            return;
         }
         svrList = new ServerList();
         try
         {
            svrList.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onServerList(svrList);
         }
      }
      
      protected function handleSelectChar(param1:ByteArray) : void
      {
         var selectedChar:int = 0;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleSelectChar");
         try
         {
            selectedChar = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onSelectChar(selectedChar);
         }
      }
      
      protected function handleServerStatusPacket(param1:ByteArray) : void
      {
         var _loc2_:int = int(param1.readUnsignedShort());
         if(loginListener)
         {
            loginListener.onServerStatus(_loc2_);
         }
      }
      
      protected function handleGeneratedCharName(param1:ByteArray) : void
      {
         var charName:String = null;
         var bytes:ByteArray = param1;
         try
         {
            charName = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onGeneratedCharName(charName);
         }
      }
      
      public function requestCharacterList(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getCharacterListRequestPacket(param1,param2);
         sendPacket(SendOpCodes.CHARLIST_REQUEST,_loc3_);
      }
      
      protected function handleServerIpPacket(param1:ByteArray) : void
      {
         var addr:InetAddress = null;
         var clientId:int = 0;
         var channelId:int = 0;
         var timeStamp:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            addr = new InetAddress();
            addr.decode(bytes);
            clientId = bytes.readInt();
            channelId = bytes.readInt();
            timeStamp = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onServerIp(addr.ip,addr.port,clientId,channelId,timeStamp);
         }
      }
      
      protected function handleLoginStatusPacket(param1:ByteArray) : void
      {
         var _loc2_:int = int(param1.readUnsignedByte());
         if(_loc2_ == 0)
         {
            if(loginListener)
            {
               loginListener.onLoginOK();
            }
         }
         else if(loginListener)
         {
            loginListener.onLoginFailed(_loc2_);
         }
      }
      
      public function loginFromUrl(param1:Object) : void
      {
         if(this.beginLaunchAuthRefresh(param1))
         {
            return;
         }
         this.sendLoginFromUrl(param1);
      }
      
      private function beginLaunchAuthRefresh(param1:Object) : Boolean
      {
         var _loc2_:String = null;
         var _loc3_:URLRequest = null;
         if(param1 == null || !param1.hasOwnProperty("launcherBaseUrl"))
         {
            return false;
         }
         _loc2_ = String(param1["launcherBaseUrl"]);
         if(_loc2_.indexOf("http://127.0.0.1:") != 0 && _loc2_.indexOf("http://localhost:") != 0)
         {
            return false;
         }
         if(this.pendingLaunchParams_ != null)
         {
            return true;
         }
         if(_loc2_.charAt(_loc2_.length - 1) != "/")
         {
            _loc2_ += "/";
         }
         this.pendingLaunchParams_ = param1;
         this.launchAuthLoader_ = new URLLoader();
         this.launchAuthLoader_.dataFormat = URLLoaderDataFormat.TEXT;
         this.launchAuthLoader_.addEventListener(Event.COMPLETE,this.onLaunchAuthRefreshComplete);
         this.launchAuthLoader_.addEventListener(IOErrorEvent.IO_ERROR,this.onLaunchAuthRefreshFailed);
         this.launchAuthLoader_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onLaunchAuthRefreshFailed);
         this.launchAuthTimer_ = new Timer(LAUNCH_AUTH_TIMEOUT_MS,1);
         this.launchAuthTimer_.addEventListener(TimerEvent.TIMER,this.onLaunchAuthRefreshFailed);
         this.launchAuthTimer_.start();
         _loc3_ = new URLRequest(_loc2_ + LAUNCH_AUTH_REFRESH_PATH + "?t=" + new Date().time);
         _loc3_.method = URLRequestMethod.GET;
         try
         {
            this.launchAuthLoader_.load(_loc3_);
            return true;
         }
         catch(error:Error)
         {
            this.clearLaunchAuthRefresh();
         }
         return false;
      }
      
      private function onLaunchAuthRefreshComplete(param1:Event) : void
      {
         var _loc2_:Object = this.pendingLaunchParams_;
         var _loc3_:URLVariables = null;
         var _loc4_:Boolean = false;
         try
         {
            _loc3_ = new URLVariables(String(this.launchAuthLoader_.data));
            _loc4_ = _loc3_.hasOwnProperty("userId") && _loc3_.hasOwnProperty("userName") && _loc3_.hasOwnProperty("serverId") && _loc3_.hasOwnProperty("time") && _loc3_.hasOwnProperty("sign") && _loc3_.hasOwnProperty("launchTicket") && String(_loc3_["userId"]) == String(_loc2_["userId"]) && String(_loc3_["userName"]) == String(_loc2_["userName"]) && String(_loc3_["serverId"]) == String(_loc2_["serverId"]) && Number(_loc3_["time"]) > 0 && String(_loc3_["sign"]).length == 64 && String(_loc3_["launchTicket"]).length >= 64;
            if(_loc4_)
            {
               _loc2_["time"] = String(_loc3_["time"]);
               _loc2_["sign"] = String(_loc3_["sign"]);
               _loc2_["launchTicket"] = String(_loc3_["launchTicket"]);
               this.logger_.debug("launch authentication refreshed immediately before login");
            }
         }
         catch(error:Error)
         {
            _loc4_ = false;
         }
         this.clearLaunchAuthRefresh();
         this.sendLoginFromUrl(_loc2_);
      }
      
      private function onLaunchAuthRefreshFailed(param1:Event) : void
      {
         var _loc2_:Object = this.pendingLaunchParams_;
         this.logger_.debug("launch authentication refresh unavailable; using pre-Flash credentials");
         this.clearLaunchAuthRefresh();
         this.sendLoginFromUrl(_loc2_);
      }
      
      private function clearLaunchAuthRefresh() : void
      {
         if(this.launchAuthTimer_ != null)
         {
            this.launchAuthTimer_.stop();
            this.launchAuthTimer_.removeEventListener(TimerEvent.TIMER,this.onLaunchAuthRefreshFailed);
            this.launchAuthTimer_ = null;
         }
         if(this.launchAuthLoader_ != null)
         {
            this.launchAuthLoader_.removeEventListener(Event.COMPLETE,this.onLaunchAuthRefreshComplete);
            this.launchAuthLoader_.removeEventListener(IOErrorEvent.IO_ERROR,this.onLaunchAuthRefreshFailed);
            this.launchAuthLoader_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onLaunchAuthRefreshFailed);
            try
            {
               this.launchAuthLoader_.close();
            }
            catch(error:Error)
            {
            }
            this.launchAuthLoader_ = null;
         }
         this.pendingLaunchParams_ = null;
      }
      
      private function sendLoginFromUrl(param1:Object) : void
      {
         var _loc3_:String = null;
         var _loc4_:ByteArray = null;
         var _loc2_:Object = {};
         if(param1 == null)
         {
            return;
         }
         for(_loc3_ in param1)
         {
            if(param1.hasOwnProperty(_loc3_))
            {
               if(_loc3_.search(/url$/ig) < 0)
               {
                  _loc2_[_loc3_] = param1[_loc3_];
               }
            }
         }
         _loc4_ = PacketCreator.getLoginPacketFromUrl(_loc2_);
         sendPacket(SendOpCodes.LOGIN_PASSWORD,_loc4_);
      }
      
      public function requestSelectCharacter(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getSelectCharacterRequestPacket(param1);
         sendPacket(SendOpCodes.CHAR_SELECT,_loc2_);
      }
      
      protected function handleAddNewCharacterEntryPacket(param1:ByteArray) : void
      {
         var charEntry:CharacterEntry = null;
         var bytes:ByteArray = param1;
         try
         {
            charEntry = new CharacterEntry();
            charEntry.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(loginListener)
         {
            loginListener.onAddNewCharacterEntry(charEntry);
         }
      }
   }
}

