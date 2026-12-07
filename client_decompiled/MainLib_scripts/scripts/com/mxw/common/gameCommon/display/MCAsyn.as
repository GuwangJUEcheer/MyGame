package com.mxw.common.gameCommon.display
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.SwfLibEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class MCAsyn extends EventDispatcher
   {
      
      private var _ready:Boolean = false;
      
      private var _data:MovieClip;
      
      private var _className:String;
      
      private var _swfName:String;
      
      private var slm:SwfLibManager;
      
      public function MCAsyn(param1:String, param2:String)
      {
         var _loc3_:String = null;
         this._swfName = param1;
         this._className = param2;
         super();
         this.slm = SwfLibManager.getInstance();
         if(!this.slm.hasPicLoaded(this._className))
         {
            _loc3_ = ImgUtil.getFullSwfName(this._swfName);
            this.slm.addEventListener(SwfLibEvent.SWF_COMPLETE,this.onSwfComplete,false,0,true);
            this.slm.addSwfToLoad(_loc3_,true);
         }
         else
         {
            this._ready = true;
            this._data = InstanceManager.createInstance(this._className);
         }
      }
      
      public function get ready() : Boolean
      {
         return this._ready;
      }
      
      public function get data() : MovieClip
      {
         return this._data;
      }
      
      private function onSwfComplete(param1:SwfLibEvent) : void
      {
         if(param1.swfUrl == ImgUtil.getFullSwfName(this._swfName))
         {
            this.slm.removeEventListener(SwfLibEvent.SWF_COMPLETE,this.onSwfComplete);
            this._ready = true;
            this._data = InstanceManager.createInstance(this._className);
            dispatchEvent(new Event(Event.COMPLETE));
         }
      }
   }
}

