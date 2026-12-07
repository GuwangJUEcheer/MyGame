package com.mxw.common.gameCommon.managers
{
   import com.mxw.common.LoaderHelper;
   import com.mxw.common.gameCommon.config.Config;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLRequest;
   import flash.net.URLStream;
   import flash.utils.ByteArray;
   
   public class DatLoadItem extends EventDispatcher
   {
      
      public var stream:URLStream;
      
      private var _datStr:String;
      
      private var errorNum:int = 0;
      
      public function DatLoadItem(param1:String)
      {
         super();
         this._datStr = param1;
      }
      
      private function handleStreamComplete(param1:Event) : void
      {
         var type:String;
         var id:String;
         var ba:ByteArray = null;
         var amfObject:Object = null;
         var e:Event = param1;
         this.removeStreamListener();
         ba = new ByteArray();
         this.stream.readBytes(ba,0,this.stream.bytesAvailable);
         ba = LoaderHelper.getInstance().decodeData(ba);
         try
         {
            amfObject = ba.readObject();
         }
         catch(error:Error)
         {
            ba = LoaderHelper.getInstance().decodeData(ba);
            amfObject = ba.readObject();
         }
         type = this.getImgType();
         id = this.getID();
         if(type == "Item")
         {
            if(!ImgManager.getInstance().data[id])
            {
               ImgManager.getInstance().data[id] = amfObject;
            }
         }
         else
         {
            if(!ImgManager.getInstance().data[type])
            {
               ImgManager.getInstance().data[type] = new Object();
            }
            ImgManager.getInstance().data[type][id] = amfObject;
         }
         dispatchEvent(e);
      }
      
      public function load() : void
      {
         this.stream = new URLStream();
         this.stream.addEventListener(Event.COMPLETE,this.handleStreamComplete);
         this.stream.addEventListener(IOErrorEvent.IO_ERROR,this.handleStreamError);
         this.stream.addEventListener(ProgressEvent.PROGRESS,this.handleStreamProgress);
         var _loc1_:URLRequest = new URLRequest();
         _loc1_.url = this.getDatUrl();
         this.stream.load(_loc1_);
      }
      
      private function getDatUrl() : String
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc1_:String = this.getImgType();
         var _loc2_:String = this.getID();
         if(_loc1_ == "Item")
         {
            _loc3_ = Config.DAT_PATH_HEAD + _loc2_ + ".dat";
            return _loc3_ + "?v=" + VersionManager.getInstance().getVersion(_loc3_);
         }
         _loc4_ = Config.DAT_PATH_HEAD + _loc1_ + "/" + this._datStr + ".dat";
         return _loc4_ + "?v=" + VersionManager.getInstance().getVersion(_loc4_);
      }
      
      private function handleStreamError(param1:Event) : void
      {
         this.removeStreamListener();
         dispatchEvent(param1);
      }
      
      private function getID() : String
      {
         return this._datStr.split("_")[1];
      }
      
      private function handleStreamProgress(param1:ProgressEvent) : void
      {
      }
      
      private function getImgType() : String
      {
         return this._datStr.split("_")[0];
      }
      
      private function removeStreamListener() : void
      {
         this.stream.removeEventListener(Event.COMPLETE,this.handleStreamComplete);
         this.stream.removeEventListener(IOErrorEvent.IO_ERROR,this.handleStreamError);
         this.stream.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.handleStreamError);
         this.stream.removeEventListener(ProgressEvent.PROGRESS,this.handleStreamProgress);
      }
      
      public function get datStr() : String
      {
         return this._datStr;
      }
   }
}

