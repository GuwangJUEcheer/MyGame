package com.mxw.uifl.base.controls
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.uifl.base.core.BUI;
   import com.mxw.uifl.base.core.Invalidation;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.utils.ChatUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   
   public class MTextSprite extends BUI
   {
      
      public static const TEXT_WIDTH:int = 245;
      
      private var facePattern:RegExp = /\[f(\d{1,2})]/gim;
      
      private var _data:Object;
      
      public var textField:TextField;
      
      private var _type:String;
      
      private var _tag:Array = [];
      
      private var replaceFaceCount:int;
      
      private var _textWidth:int;
      
      private var faceContainer:Sprite;
      
      protected var back:Sprite;
      
      public function MTextSprite(param1:int = 245)
      {
         super();
         this._textWidth = param1;
         this.mouseEnabled = false;
         this.back = new Sprite();
         this.back.mouseEnabled = false;
         addChild(this.back);
         this.back.graphics.beginFill(16711680,0);
         this.back.graphics.drawRect(0,0,10,10);
         this.back.graphics.endFill();
         this.faceContainer = new Sprite();
         this.faceContainer.mouseEnabled = false;
         addChild(this.faceContainer);
         this.faceContainer.graphics.beginFill(16711680,0);
         this.faceContainer.graphics.drawRect(0,0,1,1);
         this.faceContainer.graphics.endFill();
         this.textField = new TextField();
         this.textField.selectable = false;
         addChild(this.textField);
         _width = 100;
         _height = 25;
      }
      
      override protected function draw() : void
      {
         if(isInvalid(Invalidation.SIZE))
         {
            this.drawLayout();
         }
         super.draw();
      }
      
      public function set text(param1:String) : void
      {
         var _loc10_:int = 0;
         var _loc13_:String = null;
         var _loc14_:int = 0;
         var _loc15_:MovieClip = null;
         var _loc16_:TextFormat = null;
         var _loc2_:TextField = new TextField();
         _loc2_.autoSize = TextFieldAutoSize.LEFT;
         _loc2_.htmlText = param1;
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.font = "Arial";
         this.textField.setTextFormat(_loc3_);
         this.textField.defaultTextFormat = _loc3_;
         this.textField.multiline = true;
         this.textField.mouseWheelEnabled = false;
         this.textField.autoSize = TextFieldAutoSize.LEFT;
         this.textField.type = TextFieldType.DYNAMIC;
         this.textField.width = this._textWidth;
         this.textField.htmlText = param1.replace(this.facePattern,this.replaceFace);
         this.textField.filters = BaseUtil.getGlowFilter();
         this.textField.wordWrap = true;
         this.textField.addEventListener(TextEvent.LINK,this.__clickTextHandler);
         _width = this.textField.width;
         var _loc4_:Number = this.textField.numLines * 18;
         var _loc5_:Array = _loc2_.text.match(this.facePattern);
         var _loc6_:String = _loc2_.text.replace(this.facePattern,this.replaceFace2);
         var _loc7_:Array = _loc6_.split("||");
         var _loc8_:int = int(_loc7_.length);
         var _loc9_:int = _loc8_ - 1;
         _loc10_ = 0;
         var _loc11_:Boolean = false;
         var _loc12_:int = 0;
         while(_loc12_ < _loc8_)
         {
            _loc10_ += String(_loc7_[_loc12_]).length;
            if(_loc12_ != _loc9_)
            {
               _loc13_ = String(_loc5_[_loc12_]).substr(1,-2);
               _loc14_ = int(_loc13_.substr(1));
               if(_loc14_ > 0 && _loc14_ <= ChatUtil.FACE_COUNT)
               {
                  _loc15_ = this.getFaceMC(_loc14_.toString());
                  if(_loc15_)
                  {
                     _loc15_.x = this.textField.getCharBoundaries(_loc10_).x;
                     _loc15_.y = this.textField.getCharBoundaries(_loc10_).y;
                     this.faceContainer.addChild(_loc15_);
                     _loc11_ = true;
                     _loc10_ += 2;
                  }
               }
            }
            _loc12_++;
         }
         if(!_loc11_)
         {
            _loc16_ = new TextFormat();
            _loc16_.leading = 3;
            this.textField.defaultTextFormat = _loc16_;
            this.textField.setTextFormat(_loc16_);
            _loc4_ = this.textField.textHeight;
         }
         else
         {
            _loc4_ = this.textField.height - this.textField.numLines;
         }
         _height = Math.max(_loc4_,this.faceContainer.height);
         this.replaceFaceCount = 0;
         this.addEvent();
      }
      
      private function __outTextHandler(param1:MouseEvent) : void
      {
         var _loc2_:ChatEvent = new ChatEvent(ChatEvent.CHECK_OUT);
         dispatchEvent(_loc2_);
      }
      
      private function __overTextHandler(param1:MouseEvent) : void
      {
         var _loc2_:ChatEvent = new ChatEvent(ChatEvent.CHECK_OVER);
         dispatchEvent(_loc2_);
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
      }
      
      private function __clickTextHandler(param1:TextEvent) : void
      {
         var _loc2_:ChatEvent = new ChatEvent(ChatEvent.CHECK_ONLINE);
         _loc2_.eventText = param1.text;
         dispatchEvent(_loc2_);
      }
      
      public function getTextField() : TextField
      {
         return this.textField;
      }
      
      public function get tag() : Array
      {
         return this._tag;
      }
      
      protected function drawLayout() : void
      {
         this.back.width = _width;
         this.back.height = _height;
         this.textField.width = _width;
         this.textField.y = 5;
      }
      
      private function replaceFace2() : String
      {
         if(arguments[1] > 0 && arguments[1] <= ChatUtil.FACE_COUNT)
         {
            return "||";
         }
         return arguments[0];
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function getFaceMC(param1:String) : MovieClip
      {
         var _loc2_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_faces_face" + param1,true);
         return _loc2_.mcIgnoreLoading;
      }
      
      private function replaceFace() : String
      {
         if(arguments[1] > 0 && arguments[1] <= ChatUtil.FACE_COUNT)
         {
            ++this.replaceFaceCount;
            if(this.replaceFaceCount <= ChatUtil.INSERT_FACE_MAX_COUNT)
            {
               return "<font size=\'12\'>　　</font>";
            }
            return "";
         }
         return "[f" + arguments[1] + "]";
      }
      
      public function set tag(param1:*) : void
      {
         this._tag = param1;
      }
      
      public function addEvent() : void
      {
         this.textField.addEventListener(MouseEvent.ROLL_OVER,this.__overTextHandler);
         this.textField.addEventListener(MouseEvent.ROLL_OUT,this.__outTextHandler);
      }
      
      public function get type() : *
      {
         return this._type;
      }
      
      public function set type(param1:*) : void
      {
         this._type = param1;
      }
   }
}

