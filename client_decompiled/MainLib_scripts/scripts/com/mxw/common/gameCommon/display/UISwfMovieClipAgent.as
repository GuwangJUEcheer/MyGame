package com.mxw.common.gameCommon.display
{
   import com.mxw.common.gameCommon.managers.SwfLibEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class UISwfMovieClipAgent extends EventDispatcher
   {
      
      private var _ignoreLoading:Boolean;
      
      private var _mcIgnoreLoading:MovieClip;
      
      private var _fullSwfName:String;
      
      private var _mcName:String;
      
      private var _h:int;
      
      private var _swfName:String;
      
      private var _w:int;
      
      private var _content:DisplayObject;
      
      public function UISwfMovieClipAgent(param1:String, param2:Boolean)
      {
         super();
         this._mcName = param1;
         this._ignoreLoading = param2;
         if(this._ignoreLoading)
         {
            this._mcIgnoreLoading = new MovieClip();
         }
         var _loc3_:DisplayObject = SwfLibManager.getInstance().getMovieclipFromClassname(this._mcName);
         if(_loc3_)
         {
            this._content = _loc3_;
            if(this._ignoreLoading)
            {
               this._mcIgnoreLoading.addChild(this._content);
            }
         }
         else
         {
            this.startload();
         }
      }
      
      public function get mcName() : String
      {
         return this._mcName;
      }
      
      private function onswflibComplete(param1:SwfLibEvent) : void
      {
         if(param1.swfUrl != this._fullSwfName)
         {
            return;
         }
         this.removeListener();
         this._content = SwfLibManager.getInstance().getMovieclipFromClassname(this._mcName);
         if(this._w > 0)
         {
            this._content.width = this._w;
         }
         if(this._h > 0)
         {
            this._content.height = this._h;
         }
         if(this._ignoreLoading && Boolean(this._content))
         {
            this._mcIgnoreLoading.addChild(this._content);
         }
         if(this._mcIgnoreLoading)
         {
            this._mcIgnoreLoading.dispatchEvent(new Event(Event.COMPLETE));
         }
      }
      
      private function onswflibError(param1:SwfLibEvent) : void
      {
         if(param1.swfUrl != this._fullSwfName)
         {
            return;
         }
         this.removeListener();
         if(this._mcIgnoreLoading)
         {
            this._mcIgnoreLoading.dispatchEvent(new Event(Event.COMPLETE));
         }
      }
      
      private function startload() : void
      {
         var _loc1_:Array = this._mcName.split("_");
         if(_loc1_.length < 3)
         {
            return;
         }
         this._swfName = _loc1_[0] + "_" + _loc1_[1];
         this._fullSwfName = SwfLibManager.getFullSwfName(this._swfName);
         SwfLibManager.getInstance().addEventListener(SwfLibEvent.SWF_COMPLETE,this.onswflibComplete);
         SwfLibManager.getInstance().addEventListener(SwfLibEvent.SWF_ERROR,this.onswflibError);
         SwfLibManager.getInstance().addSwfToLoad(this._fullSwfName,true,false,true);
      }
      
      public function get ignoreLoading() : Boolean
      {
         return this._ignoreLoading;
      }
      
      public function set h(param1:int) : void
      {
         this._h = param1;
         if(this._content)
         {
            this._content.height = this._h;
         }
      }
      
      public function get mcIgnoreLoading() : MovieClip
      {
         return this._mcIgnoreLoading;
      }
      
      private function removeListener() : void
      {
         SwfLibManager.getInstance().removeEventListener(SwfLibEvent.SWF_COMPLETE,this.onswflibComplete);
         SwfLibManager.getInstance().removeEventListener(SwfLibEvent.SWF_ERROR,this.onswflibError);
      }
      
      public function get fullSwfName() : String
      {
         return this._fullSwfName;
      }
      
      public function get swfName() : String
      {
         return this._swfName;
      }
      
      public function get isContentReady() : Boolean
      {
         return this.content != null;
      }
      
      public function set w(param1:int) : void
      {
         this._w = param1;
         if(this._content)
         {
            this._content.width = this._w;
         }
      }
      
      public function get content() : DisplayObject
      {
         return this._content;
      }
   }
}

