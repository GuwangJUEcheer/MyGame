package com.mxw.common.gameCommon.managers
{
   import com.mxw.common.API;
   import com.mxw.common.DatCrypto;
   import com.mxw.common.LoaderHelper;
   import com.mxw.common.ResCrypto;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.uifl.create.Dialog;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.Loader;
   import flash.display.LoaderInfo;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.HTTPStatusEvent;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.external.ExternalInterface;
   import flash.net.URLRequest;
   import flash.net.URLStream;
   import flash.system.ApplicationDomain;
   import flash.system.LoaderContext;
   import flash.utils.ByteArray;
   import flash.utils.getTimer;
   
   public class ResourceManager extends EventDispatcher
   {
      
      public static const STREAM_LEN:int = 4;
      
      public static const TIME_RESTART_STREAM:int = 30000;
      
      public static const TIME_CHECK:int = 2000;
      
      public static const TIME_PROGRESS_STATIC:int = 20000;
      
      private static var _datAlertShown:Boolean = false;
      
      private var _sonLoaderContext:LoaderContext;
      
      private var _indexFirstResGet:int = 0;
      
      protected var _streamHttpStats:Array = [];
      
      protected var _currentResourceLoadedAry:Array = new Array();
      
      private var loaderContext:LoaderContext;
      
      protected var _key:String = "as3y_sdfs_234;}&dfg";
      
      private var _sonApplicationDomain:ApplicationDomain;
      
      public var needLoad:Boolean = false;
      
      protected var _resources:Array = [];
      
      protected var _startIndex:int = 0;
      
      protected var _streamStratTime:Array = [];
      
      protected var _streamAry:Array = [];
      
      protected var _request:URLRequest = new URLRequest();
      
      protected var _loaderAry:Array = [];
      
      protected var _streamProgressTime:Array = [];
      
      protected var _methold:String = "base64-huffman-md5";
      
      private var _needToGetFromFirst:Boolean = true;
      
      protected var _loadingRes:Array = [];
      
      protected var _streamAvailable:Array = [];
      
      private var idleArray:Array;
      
      private var _loading:Boolean;
      
      protected var lastCheckTime:int = 0;
      
      public function ResourceManager()
      {
         var _loc2_:URLStream = null;
         var _loc3_:Loader = null;
         super();
         this._loading = false;
         var _loc1_:int = 0;
         while(_loc1_ < STREAM_LEN)
         {
            _loc2_ = new URLStream();
            _loc2_.addEventListener(Event.COMPLETE,this.handleStreamComplete);
            _loc2_.addEventListener(IOErrorEvent.IO_ERROR,this.handleStreamError);
            _loc2_.addEventListener(Event.OPEN,this.handlerStreamOpen);
            _loc2_.addEventListener(HTTPStatusEvent.HTTP_STATUS,this.handlerStreamHttpStatus);
            _loc2_.addEventListener(ProgressEvent.PROGRESS,this.handleStreamProgress);
            this._streamAry.push(_loc2_);
            _loc3_ = new Loader();
            _loc3_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.handleLoaderComplete);
            this._loaderAry.push(_loc3_);
            this._loadingRes.push(null);
            this._streamAvailable.push(true);
            this._currentResourceLoadedAry.push(0);
            this._streamStratTime.push(0);
            this._streamHttpStats.push(0);
            this._streamProgressTime.push(0);
            _loc1_++;
         }
         this.loaderContext = new LoaderContext(false,ApplicationDomain.currentDomain);
      }
      
      public static function getInstance() : ResourceManager
      {
         return InstanceManager.createSingletonInstance(ResourceManager);
      }
      
      public function output() : void
      {
         TraceUtil.debugTrace("->>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>-");
         var _loc1_:int = 0;
         while(_loc1_ < this._resources.length)
         {
            TraceUtil.debugTrace((this._resources[_loc1_] as Resource).url + "&&status" + (this._resources[_loc1_] as Resource).ok);
            _loc1_++;
         }
         TraceUtil.debugTrace("->>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>-");
      }
      
      public function getResource(param1:String) : Resource
      {
         var _loc2_:Resource = null;
         var _loc3_:int = 0;
         while(_loc3_ < this._resources.length)
         {
            if(this._resources[_loc3_].url == param1)
            {
               _loc2_ = this._resources[_loc3_];
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function todayMob(param1:Array) : void
      {
      }
      
      protected function get totalBytes() : int
      {
         var _loc1_:int = 0;
         var _loc2_:Resource = null;
         var _loc3_:int = this._startIndex;
         while(_loc3_ < this._resources.length)
         {
            _loc2_ = this._resources[_loc3_];
            _loc1_ += _loc2_.size;
            _loc3_++;
         }
         return _loc1_;
      }
      
      protected function decodeStreamToByteArray(param1:URLStream, param2:Resource) : ByteArray
      {
         var _loc3_:ByteArray = null;
         _loc3_ = new ByteArray();
         param1.readBytes(_loc3_,0,param1.bytesAvailable);
         try
         {
            if(Boolean(param2) && Boolean(param2.url) && param2.url.indexOf("GameData.dat") != -1)
            {
               return DatCrypto.decrypt(_loc3_);
            }
         }
         catch(e:Error)
         {
            throw e;
         }
         if(Config.hasLauncherResourceProxy())
         {
            return _loc3_;
         }
         try
         {
            return ResCrypto.decrypt(_loc3_);
         }
         catch(e:Error)
         {
         }
         return _loc3_;
      }
      
      private function showDatAlert(param1:String) : void
      {
         if(_datAlertShown)
         {
            return;
         }
         _datAlertShown = true;
         try
         {
            if(API.stage)
            {
               Dialog.showMessageDialog(param1,API.stage);
               return;
            }
         }
         catch(dialogError:Error)
         {
         }
         try
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("alert",param1);
               return;
            }
         }
         catch(error:Error)
         {
         }
         trace("[DatDebug] " + param1);
      }
      
      public function clear() : void
      {
         var _loc4_:Resource = null;
         var _loc5_:int = 0;
         var _loc6_:Loader = null;
         var _loc7_:int = 0;
         var _loc1_:Array = [];
         var _loc2_:* = 0;
         var _loc3_:int = int(this._resources.length);
         while(_loc2_ < _loc3_)
         {
            _loc4_ = this._resources[_loc2_] as Resource;
            if(_loc4_.removeWhileChangeMap || (_loc4_.ok != 0 || _loc4_.ok != 1))
            {
               _loc1_.push(_loc2_);
               _loc5_ = this._loadingRes.indexOf(_loc4_);
               if(_loc5_ != -1)
               {
                  (this._streamAry[_loc5_] as URLStream).close();
                  _loc6_ = this._loaderAry[_loc5_] as Loader;
                  _loc6_.contentLoaderInfo.removeEventListener(Event.COMPLETE,this.handleLoaderComplete);
                  _loc6_ = new Loader();
                  _loc6_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.handleLoaderComplete);
                  this._loaderAry[_loc5_] = _loc6_;
                  this._streamAvailable[_loc5_] = true;
                  this._streamHttpStats[_loc5_] = 0;
                  this._streamProgressTime[_loc5_] = 0;
                  this._streamStratTime[_loc5_] = 0;
                  this._loadingRes[_loc5_] = null;
                  this._currentResourceLoadedAry[_loc5_] = 0;
               }
               _loc4_.ok = 4;
            }
            _loc2_++;
         }
         _loc2_ = int(_loc1_.length - 1);
         while(_loc2_ >= 0)
         {
            _loc7_ = int(_loc1_[_loc2_]);
            this._resources.splice(_loc7_,1);
            _loc2_--;
         }
         this._sonLoaderContext = null;
         this._sonApplicationDomain = null;
         this.resetStartIndex();
         this.endCheck();
         this._needToGetFromFirst = true;
      }
      
      protected function loadResource(param1:Resource) : void
      {
         this.addResource(param1);
         this.startLoad();
      }
      
      protected function handleStreamProgress(param1:ProgressEvent) : void
      {
         var _loc2_:URLStream = param1.currentTarget as URLStream;
         var _loc3_:int = this._streamAry.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         this._currentResourceLoadedAry[_loc3_] = param1.bytesLoaded / param1.bytesTotal;
         this._streamHttpStats[_loc3_] = 1;
         this._streamProgressTime[_loc3_] = getTimer();
         dispatchEvent(param1);
         var _loc4_:ResourceManagerEvent = new ResourceManagerEvent(ResourceManagerEvent.ONE_PROGRESS);
         _loc4_.resource = this._loadingRes[_loc3_];
         _loc4_.data = this._currentResourceLoadedAry[_loc3_];
         dispatchEvent(_loc4_);
      }
      
      public function tick() : void
      {
         var _loc2_:int = 0;
         var _loc3_:Resource = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc1_:int = getTimer();
         if(_loc1_ - this.lastCheckTime >= TIME_CHECK)
         {
            this.lastCheckTime = _loc1_;
            _loc2_ = 0;
            while(_loc2_ < STREAM_LEN)
            {
               if(!this._streamAvailable[_loc2_])
               {
                  _loc3_ = this._loadingRes[_loc2_] as Resource;
                  if(this._streamHttpStats[_loc2_] == 0)
                  {
                     _loc4_ = _loc1_ - this._streamStratTime[_loc2_];
                     if(_loc4_ > TIME_RESTART_STREAM)
                     {
                        ++_loc3_.failTime;
                        if(_loc3_.failTime >= 3 && !_loc3_.makeSureSuccess)
                        {
                           this.failOneRes(_loc3_,_loc2_);
                        }
                        else
                        {
                           this.restartStream(_loc2_);
                        }
                     }
                  }
                  else
                  {
                     _loc5_ = _loc1_ - this._streamProgressTime[_loc2_];
                     if(_loc5_ > TIME_PROGRESS_STATIC)
                     {
                        ++_loc3_.failTime;
                        if(_loc3_.failTime >= 3 && !_loc3_.makeSureSuccess)
                        {
                           this.failOneRes(_loc3_,_loc2_);
                        }
                        else
                        {
                           this.restartStream(_loc2_);
                        }
                     }
                  }
               }
               _loc2_++;
            }
         }
         this.startLoad();
      }
      
      public function failOneRes(param1:Resource, param2:int) : void
      {
         var _loc3_:ResourceManagerEvent = new ResourceManagerEvent(ResourceManagerEvent.ONE_ERROR);
         _loc3_.resource = param1;
         _loc3_.resource.ok = 3;
         dispatchEvent(_loc3_);
         (this._streamAry[param2] as URLStream).close();
         this._streamAvailable[param2] = true;
         this._streamHttpStats[param2] = 0;
         this._streamProgressTime[param2] = 0;
         this._streamStratTime[param2] = 0;
         this._loadingRes[param2] = null;
         this._currentResourceLoadedAry[param2] = 0;
         this.endCheck();
      }
      
      protected function handlerStreamHttpStatus(param1:Event) : void
      {
         var _loc2_:URLStream = param1.currentTarget as URLStream;
         var _loc3_:int = this._streamAry.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         this._streamHttpStats[_loc3_] = 1;
      }
      
      protected function onBytesComplete(param1:ByteArray, param2:int) : void
      {
         var _loc4_:Loader = null;
         var _loc5_:LoaderContext = null;
         var _loc3_:Resource = this._loadingRes[param2];
         if(_loc3_.type == ResourceType.CLASS_LIB)
         {
            _loc3_.initalize(param1);
            _loc4_ = this._loaderAry[param2];
            if(_loc3_.encrypt && Config.RESOURCE_ENCRYPTION_ENABLED)
            {
               LoaderHelper.getInstance().helpToLoad(param1,_loc4_,new LoaderContext(false,ApplicationDomain.currentDomain));
            }
            else
            {
               if(_loc3_.removeWhileChangeMap)
               {
                  if(this._sonLoaderContext == null)
                  {
                     this._sonApplicationDomain = new ApplicationDomain(ApplicationDomain.currentDomain);
                     this._sonLoaderContext = new LoaderContext(false,this._sonApplicationDomain);
                  }
                  _loc5_ = this._sonLoaderContext;
               }
               else
               {
                  _loc5_ = this.loaderContext;
               }
               _loc4_.loadBytes(param1,_loc5_);
            }
         }
         else
         {
            if(_loc3_.encrypt)
            {
               param1 = LoaderHelper.getInstance().decodeData(param1);
            }
            _loc3_.initalize(param1);
            this.exeResourceInitComplete(param2);
         }
      }
      
      protected function handleStreamComplete(param1:Event) : void
      {
         var _loc5_:ByteArray = null;
         var _loc2_:URLStream = param1.currentTarget as URLStream;
         var _loc3_:int = this._streamAry.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         var _loc4_:Resource = this._loadingRes[_loc3_];
         if(Boolean(_loc4_) && _loc4_.ok != 4)
         {
            _loc5_ = this.decodeStreamToByteArray(_loc2_,_loc4_);
            this.onBytesComplete(_loc5_,_loc3_);
         }
         else
         {
            this._streamAvailable[_loc3_] = true;
            this._streamHttpStats[_loc3_] = 0;
            this._streamProgressTime[_loc3_] = 0;
            this._streamStratTime[_loc3_] = 0;
            this._loadingRes[_loc3_] = null;
            this._currentResourceLoadedAry[_loc3_] = 0;
            this.endCheck();
         }
      }
      
      protected function handleLoaderComplete(param1:Event) : void
      {
         var _loc5_:Loader = null;
         var _loc2_:LoaderInfo = param1.currentTarget as LoaderInfo;
         var _loc3_:int = -1;
         var _loc4_:int = 0;
         while(_loc4_ < this._loaderAry.length)
         {
            _loc5_ = this._loaderAry[_loc4_] as Loader;
            if(_loc5_.contentLoaderInfo == _loc2_)
            {
               _loc3_ = _loc4_;
               (this._streamAry[_loc4_] as URLStream).close();
               _loc5_.unload();
               break;
            }
            _loc4_++;
         }
         if(_loc3_ != -1)
         {
            this.exeResourceInitComplete(_loc3_);
         }
      }
      
      protected function getFirstResWaitToLoad() : Resource
      {
         var _loc2_:Resource = null;
         if(this._needToGetFromFirst == true)
         {
            this._needToGetFromFirst = false;
            this._indexFirstResGet = 0;
         }
         var _loc1_:int = this._indexFirstResGet;
         while(_loc1_ < this._resources.length)
         {
            _loc2_ = this._resources[_loc1_];
            if(_loc2_.ok == 0)
            {
               this._indexFirstResGet = _loc1_;
               return _loc2_;
            }
            _loc1_++;
         }
         return null;
      }
      
      public function addIdleDownload(param1:Resource) : void
      {
         if(this.idleArray == null)
         {
            this.idleArray = new Array();
         }
         this.idleArray.push(param1);
      }
      
      protected function getFirstAvailableStreamIndex() : int
      {
         var _loc1_:int = -1;
         var _loc2_:int = 0;
         while(_loc2_ < STREAM_LEN)
         {
            if(this._streamAvailable[_loc2_])
            {
               _loc1_ = _loc2_;
               break;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function get total() : int
      {
         return this._resources.length;
      }
      
      public function get percent() : Number
      {
         return this.loadedBytes / this.totalBytes;
      }
      
      public function get busyNum() : int
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         while(_loc2_ < STREAM_LEN)
         {
            if(!this._streamAvailable[_loc2_])
            {
               _loc1_++;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      protected function resetStartIndex() : void
      {
         this._startIndex = this._resources.length;
      }
      
      public function addResource(param1:Resource) : void
      {
         this._resources.push(param1);
      }
      
      public function get sonApplicationDomain() : ApplicationDomain
      {
         return this._sonApplicationDomain;
      }
      
      private function exeResourceInitComplete(param1:int) : void
      {
         var _loc3_:ResourceManagerEvent = null;
         var _loc2_:Resource = this._loadingRes[param1];
         if(Boolean(_loc2_) && _loc2_.ok != 4)
         {
            _loc2_.ok = 2;
            _loc3_ = new ResourceManagerEvent(ResourceManagerEvent.ONE_COMPLETE);
            _loc3_.resource = _loc2_;
            dispatchEvent(_loc3_);
         }
         this._streamAvailable[param1] = true;
         this._streamHttpStats[param1] = 0;
         this._streamProgressTime[param1] = 0;
         this._streamStratTime[param1] = 0;
         this._loadingRes[param1] = null;
         this._currentResourceLoadedAry[param1] = 0;
         this.endCheck();
      }
      
      public function loadAll() : void
      {
         if(!this._loading)
         {
            this.startLoad();
         }
      }
      
      protected function hasAllResLoaded() : Boolean
      {
         var _loc2_:Resource = null;
         var _loc1_:* = int(this._resources.length - 1);
         while(_loc1_ >= 0)
         {
            _loc2_ = this._resources[_loc1_];
            if(_loc2_.ok == 0 || _loc2_.ok == 1)
            {
               return false;
            }
            _loc1_--;
         }
         return true;
      }
      
      protected function handleStreamError(param1:IOErrorEvent) : void
      {
         var _loc2_:URLStream = param1.currentTarget as URLStream;
         var _loc3_:int = this._streamAry.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         var _loc4_:Resource = this._loadingRes[_loc3_];
         if(Boolean(_loc4_) && _loc4_.ok != 4)
         {
            ++_loc4_.failTime;
            if(_loc4_.failTime >= 3 && !_loc4_.makeSureSuccess)
            {
               this.failOneRes(_loc4_,_loc3_);
            }
            else
            {
               this.restartStream(_loc3_);
            }
         }
      }
      
      protected function startLoad() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Boolean = true;
         while(_loc2_)
         {
            _loc2_ = this.exeStartLoad();
            if(++_loc1_ > 20)
            {
               _loc2_ = false;
            }
         }
         if(this.busyNum == 0)
         {
            if(Boolean(this.idleArray) && this.idleArray.length > 0)
            {
               this.addResource(this.idleArray.shift());
            }
         }
      }
      
      protected function handlerStreamOpen(param1:Event) : void
      {
         var _loc2_:URLStream = param1.currentTarget as URLStream;
         var _loc3_:int = this._streamAry.indexOf(_loc2_);
         if(_loc3_ == -1)
         {
            return;
         }
         this._streamHttpStats[_loc3_] = 1;
         this._streamProgressTime[_loc3_] = getTimer();
      }
      
      private function endCheck() : void
      {
         var _loc1_:Boolean = this.hasAllResLoaded();
         if(_loc1_)
         {
            this._loading = false;
            this.needLoad = false;
            this._startIndex = this._resources.length;
            dispatchEvent(new Event(Event.COMPLETE));
         }
         else
         {
            this.needLoad = true;
         }
      }
      
      protected function restartStream(param1:int) : void
      {
         var _loc2_:URLStream = this._streamAry[param1];
         _loc2_.close();
         var _loc3_:Resource = this._loadingRes[param1];
         this._request.url = _loc3_.url + Math.floor(100 * Math.random());
         _loc2_.load(this._request);
         _loc3_.ok = 1;
         this._streamAvailable[param1] = false;
         this._streamHttpStats[param1] = 0;
         this._streamProgressTime[param1] = 0;
         this._streamStratTime[param1] = getTimer();
         this._loadingRes[param1] = _loc3_;
         this._loading = true;
         this.needLoad = false;
      }
      
      protected function get loadedBytes() : int
      {
         var _loc2_:Resource = null;
         var _loc4_:int = 0;
         var _loc1_:int = 0;
         _loc2_ = null;
         var _loc3_:int = this._startIndex;
         while(_loc3_ < this._resources.length)
         {
            _loc2_ = this._resources[_loc3_];
            switch(_loc2_.ok)
            {
               case 0:
                  break;
               case 1:
                  _loc4_ = this._loadingRes.indexOf(_loc2_);
                  if(_loc4_ != -1)
                  {
                     _loc1_ += _loc2_.size * this._currentResourceLoadedAry[_loc4_];
                  }
                  break;
               case 2:
               case 3:
                  _loc1_ += _loc2_.size;
            }
            _loc3_++;
         }
         return _loc1_;
      }
      
      protected function exeStartLoad() : Boolean
      {
         var _loc1_:int = this.getFirstAvailableStreamIndex();
         if(_loc1_ == -1)
         {
            this.needLoad = false;
            return false;
         }
         var _loc2_:Resource = this.getFirstResWaitToLoad();
         if(_loc2_ == null)
         {
            this.needLoad = false;
            return false;
         }
         var _loc3_:URLStream = this._streamAry[_loc1_];
         this._request.url = _loc2_.url;
         _loc3_.load(this._request);
         _loc2_.ok = 1;
         this._streamAvailable[_loc1_] = false;
         this._streamHttpStats[_loc1_] = 0;
         this._streamProgressTime[_loc1_] = 0;
         this._streamStratTime[_loc1_] = getTimer();
         this._loadingRes[_loc1_] = _loc2_;
         this._loading = true;
         this.needLoad = false;
         return true;
      }
   }
}

