package com.mxw.uifl.controls.troop
{
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.ChatEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class LeaveWordWindowCell extends MWindow
   {
      
      public static const TEXT_WIDTH:int = 160;
      
      private var _height:Number;
      
      private var _width:Number;
      
      private var _data:*;
      
      public var btn:MButton3;
      
      private var back:Sprite;
      
      public var tf:TextField;
      
      public function LeaveWordWindowCell()
      {
         super();
         this.init();
      }
      
      private function setSize(param1:Number, param2:Number) : void
      {
         this._width = param1;
         this._height = param2;
         this.draw();
      }
      
      protected function draw() : void
      {
         this.drawLayout();
      }
      
      override public function get width() : Number
      {
         return this._width;
      }
      
      override public function set height(param1:Number) : void
      {
         if(this._height == param1)
         {
            return;
         }
         this.setSize(this.width,param1);
      }
      
      public function init() : void
      {
         this.back = new Sprite();
         this.back.mouseEnabled = false;
         addChild(this.back);
         this.back.graphics.beginFill(16711680,0);
         this.back.graphics.drawRect(0,0,10,10);
         this.back.graphics.endFill();
         this.btn = new LeaveWordCloseBtnF();
         this.btn.x = 2;
         this.btn.y = 2;
         this.btn.addEventListener(MouseEvent.CLICK,this.onClickBtn,false,0,true);
         addChild(this.btn);
         this.tf = new TextField();
         this.tf.x = this.btn.x + this.btn.width - 2;
         this.tf.y = this.btn.y;
         addChild(this.tf);
      }
      
      override public function set width(param1:Number) : void
      {
         if(this._width == param1)
         {
            return;
         }
         this.setSize(param1,this.height);
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
      }
      
      protected function drawLayout() : void
      {
         this.back.width = this._width;
         this.back.height = this._height;
         this.tf.width = this._width - this.btn.width;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function text(param1:String) : void
      {
         var _loc2_:TextField = new TextField();
         _loc2_.autoSize = TextFieldAutoSize.LEFT;
         _loc2_.htmlText = param1;
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.font = "Arial";
         this.tf.setTextFormat(_loc3_);
         this.tf.defaultTextFormat = _loc3_;
         this.tf.multiline = true;
         this.tf.mouseWheelEnabled = false;
         this.tf.autoSize = TextFieldAutoSize.LEFT;
         this.tf.type = TextFieldType.DYNAMIC;
         this.tf.filters = BaseUtil.getGlowFilter();
         this.tf.wordWrap = true;
         this.tf.htmlText = param1;
         this._width = this.btn.width + this.tf.width;
         var _loc4_:Number = this.tf.numLines * 18;
         this._height = this.tf.textHeight;
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         var _loc2_:ChatEvent = new ChatEvent(ChatEvent.LEAVE_WORD_DELETE);
         _loc2_.msgId = this._data.id;
         EventManager.dispatchEvent(_loc2_);
      }
   }
}

