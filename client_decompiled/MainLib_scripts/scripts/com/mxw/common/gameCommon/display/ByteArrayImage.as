package com.mxw.common.gameCommon.display
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.SwfLibEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   
   public class ByteArrayImage extends MovieClip
   {
      
      public var imgReady:Boolean;
      
      private var _h:int;
      
      protected var _origin:Object;
      
      protected var _data:*;
      
      public var displayContent:Bitmap;
      
      private var _w:int;
      
      public var _removeWhildChangeMap:Boolean = false;
      
      public function ByteArrayImage(param1:* = null, param2:Boolean = false)
      {
         super();
         this.data = param1;
         this.displayContent = new Bitmap();
         addChild(this.displayContent);
         this._removeWhildChangeMap = param2;
      }
      
      public function setSize(param1:int, param2:int) : void
      {
         this._w = param1;
         this._h = param2;
         if(this.displayContent.bitmapData)
         {
            this.displayContent.width = param1;
            this.displayContent.height = param2;
         }
      }
      
      public function get origin() : Object
      {
         return this._origin;
      }
      
      private function onSwfError(param1:SwfLibEvent) : void
      {
         if(param1.swfUrl == ImgUtil.getFullSwfName(this._data.swfName))
         {
            SwfLibManager.getInstance().removeEventListener(SwfLibEvent.SWF_COMPLETE,this.onSwfComplete);
            SwfLibManager.getInstance().removeEventListener(SwfLibEvent.SWF_ERROR,this.onSwfError);
            this.imgReady = true;
            this.addsp();
         }
      }
      
      public function set origin(param1:Object) : void
      {
         if(param1 != null && param1.hasOwnProperty("x") && param1.hasOwnProperty("y"))
         {
            this._origin = param1;
            this.displayContent.x = -this._origin.x;
            this.displayContent.y = -this._origin.y;
         }
      }
      
      private function addsp() : void
      {
         if(Config.RUN_MODE == Config.RUN_MODE_DEBUG)
         {
         }
      }
      
      public function set data(param1:*) : void
      {
         this.imgReady = false;
         if(param1 == null)
         {
            return;
         }
         this._data = param1;
         if(SwfLibManager.getInstance().hasPicLoaded(param1.className))
         {
            this.imgReady = true;
            this.displayContent.bitmapData = SwfLibManager.getInstance().getBitmapDataFromClassName(param1.className);
         }
         else if(SwfLibManager.getInstance().hasSWfLoaded(ImgUtil.getFullSwfName(param1.swfName)) == 3)
         {
            this.addsp();
         }
         else
         {
            this.displayContent.bitmapData = null;
            SwfLibManager.getInstance().addEventListener(SwfLibEvent.SWF_COMPLETE,this.onSwfComplete,false,0,true);
            SwfLibManager.getInstance().addEventListener(SwfLibEvent.SWF_ERROR,this.onSwfError,false,0,true);
            SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(param1.swfName),true,this._removeWhildChangeMap);
         }
      }
      
      private function onSwfComplete(param1:SwfLibEvent) : void
      {
         var _loc2_:int = SwfLibManager.getInstance().hasSWfLoaded(param1.swfUrl);
         if(param1.swfUrl == ImgUtil.getFullSwfName(this._data.swfName) && (_loc2_ == 2 || _loc2_ == 3))
         {
            SwfLibManager.getInstance().removeEventListener(SwfLibEvent.SWF_COMPLETE,this.onSwfComplete);
            SwfLibManager.getInstance().removeEventListener(SwfLibEvent.SWF_ERROR,this.onSwfError);
            this.imgReady = true;
            this.displayContent.bitmapData = SwfLibManager.getInstance().getBitmapDataFromClassName(this._data.className);
            if(this._w > 0 && this._h > 0)
            {
               this.displayContent.width = this._w;
               this.displayContent.height = this._h;
            }
            dispatchEvent(new Event(Event.COMPLETE));
         }
      }
      
      public function clone() : ByteArrayImage
      {
         var _loc1_:ByteArrayImage = new ByteArrayImage(null,this._removeWhildChangeMap);
         _loc1_.data = this._data;
         _loc1_.origin = this.origin;
         return _loc1_;
      }
   }
}

