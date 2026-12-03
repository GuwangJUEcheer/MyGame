package com.mxw.uifl.base.controls
{
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.Loader;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.net.LocalConnection;
   import flash.net.URLRequest;
   
   public class AS2LinkCompoment extends Sprite
   {
      
      private var _onReady:Function;
      
      private var _height:Number = 10;
      
      private var _width:Number = 10;
      
      private var _click:Function;
      
      internal var caller:LocalConnection;
      
      private var _serverName:String = "";
      
      private var _out:Function;
      
      internal var loader:Loader;
      
      private var _link:String = "";
      
      private var _randomId:String = "";
      
      internal var _as2Ready:Boolean = false;
      
      private var _name:String = "";
      
      private var _swfName:String = "";
      
      private var _over:Function;
      
      private var _sname:String = "";
      
      public function AS2LinkCompoment(param1:String, param2:String, param3:Function = null, param4:Function = null, param5:Function = null, param6:Function = null)
      {
         super();
         this._link = param2;
         this._over = param5;
         this._click = param4;
         this._out = param6;
         this._onReady = param3;
         this._sname = param1;
         this.addEventListener(Event.ADDED_TO_STAGE,this.initlize);
      }
      
      public function as2Ready() : void
      {
         this._as2Ready = true;
         this.caller.send("HY_AS2_" + this._serverName + "_" + this._randomId + "_SERVER","setUrl",this._link);
         this.caller.send("HY_AS2_" + this._serverName + "_" + this._randomId + "_SERVER","setButtonSize",this._width,this._height);
         if(this._onReady != null)
         {
            this._onReady();
         }
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
         this._width = param1;
         this._height = param2;
         if(this._as2Ready)
         {
            this.caller.send("HY_AS2_" + this._serverName + "_" + this._randomId + "_SERVER","setButtonSize",this._width,this._height);
         }
      }
      
      public function outHandler() : void
      {
         if(this._out != null)
         {
            this._out();
         }
      }
      
      public function overHandler() : void
      {
         if(this._over != null)
         {
            this._over();
         }
      }
      
      public function clickHandler() : void
      {
         if(this._click != null)
         {
            this._click();
         }
      }
      
      private function mouseClickHandle(param1:MouseEvent) : void
      {
         if(!this._as2Ready)
         {
            Util.goURL(this._link,"_blank");
         }
         if(this._click != null)
         {
            this._click();
         }
      }
      
      private function removelize(param1:Event) : void
      {
      }
      
      private function initlize(param1:Event) : void
      {
         var arySwfStr:Array;
         var evt:Event = param1;
         this.removeEventListener(Event.ADDED_TO_STAGE,this.initlize);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.removelize);
         if(this.caller != null)
         {
            return;
         }
         arySwfStr = this._sname.split("_");
         if(arySwfStr.length < 2)
         {
            return;
         }
         this._randomId = (new Date().getTime() + Math.floor(Math.random() * 100000000)).toString();
         this._swfName = arySwfStr[0] + "_" + arySwfStr[1];
         this._serverName = arySwfStr[1];
         this._name = SwfLibManager.getFullSwfName(this._swfName) + "&serverName=" + this._serverName + "_" + this._randomId;
         this.caller = new LocalConnection();
         try
         {
            this.caller.connect("HY_AS3_" + this._serverName + "_" + this._randomId + "_SERVER");
            TraceUtil.debugTrace("链接localconnection:" + this._serverName + "_" + this._randomId);
            this.caller.client = this;
         }
         catch(e:Error)
         {
         }
         this.loader = new Loader();
         this.loader.load(new URLRequest(this._name));
         this.loader.x = this.loader.y = 0;
         this.loader.mouseEnabled = false;
         this.addChild(this.loader);
         if(this._click != null)
         {
            this.addEventListener(MouseEvent.CLICK,this.mouseClickHandle);
         }
      }
   }
}

