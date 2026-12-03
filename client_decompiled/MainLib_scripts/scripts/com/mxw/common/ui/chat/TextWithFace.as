package com.mxw.common.ui.chat
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class TextWithFace extends Sprite
   {
      
      private static const FACE_COUNT:int = 36;
      
      private static const INSERT_FACE_MAX_COUNT:int = 5;
      
      private static var replaceFaceCount:int = 0;
      
      private var _aryFaces:Array;
      
      private var _isHaveFace:Boolean = false;
      
      private var fontColor:String = "#846507";
      
      private var _textFormat:TextFormat;
      
      private var _faceCon:Sprite;
      
      private const MAX_WIDTH:Number = 120;
      
      private const FLAG:String = "<font size=\'24\'>　</font>";
      
      private var _textfield:TextField;
      
      public function TextWithFace()
      {
         super();
         this.init();
      }
      
      public function setWidth(param1:Number) : void
      {
         this._textfield.width = param1;
      }
      
      private function init() : void
      {
         this._textfield = new TextField();
         this._textFormat = new TextFormat();
         this._textFormat.align = "left";
         this._textfield.wordWrap = true;
         this._textfield.autoSize = "left";
         this._textfield.width = this.MAX_WIDTH;
         this.addChild(this._textfield);
         this._faceCon = new Sprite();
         this._faceCon.graphics.beginFill(16711680,0);
         this._faceCon.graphics.drawRect(0,0,1,1);
         this._faceCon.graphics.endFill();
         this.addChild(this._faceCon);
         this._aryFaces = new Array();
      }
      
      public function setColor(param1:String) : void
      {
         this.fontColor = param1;
      }
      
      private function getFaceMC(param1:String) : Sprite
      {
         var _loc2_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_faces_face" + param1,true);
         return _loc2_.mcIgnoreLoading;
      }
      
      public function getTextHeight() : Number
      {
         return this._textfield.height;
      }
      
      public function setText(param1:String) : void
      {
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:Rectangle = null;
         var _loc9_:Sprite = null;
         if(!param1)
         {
            return;
         }
         this._textfield.text = "";
         var _loc2_:int = 0;
         if(this._aryFaces)
         {
            _loc2_ = 0;
            while(_loc2_ < this._aryFaces.length)
            {
               this._faceCon.removeChild(this._aryFaces[_loc2_] as DisplayObject);
               _loc2_++;
            }
         }
         this._aryFaces = [];
         var _loc3_:RegExp = /\[f\d{1,2}\]/gim;
         var _loc4_:Array = this.filterFace(param1.match(_loc3_));
         param1 = param1.replace(_loc3_,this.replaceFace);
         replaceFaceCount = 0;
         param1 = "<font size=\'12\' color=\'" + this.fontColor + "\'>" + param1 + "</font>";
         this._textfield.htmlText = param1;
         _loc2_ = 0;
         var _loc5_:* = 0;
         _loc2_ = 0;
         while(_loc2_ < this._textfield.text.length)
         {
            if(this._textfield.text.charAt(_loc2_) == "　")
            {
               this._isHaveFace = true;
               _loc6_ = _loc4_[_loc5_++];
               _loc7_ = _loc6_.replace(/\[f/g,"").replace(/\]/g,"");
               _loc8_ = this._textfield.getCharBoundaries(_loc2_);
               if(_loc8_ != null && int(_loc7_) > 0 && int(_loc7_) <= FACE_COUNT)
               {
                  _loc9_ = this.getFaceMC(_loc7_);
                  this._faceCon.addChild(_loc9_);
                  this._aryFaces.push(_loc9_);
                  _loc9_.x = this._textfield.x + _loc8_.x - 2;
                  _loc9_.y = this._textfield.y + _loc8_.y;
               }
            }
            _loc2_++;
         }
      }
      
      private function replaceFace() : String
      {
         var _loc2_:String = arguments[0].replace(/\[f/g,"").replace(/\]/g,"");
         if(int(_loc2_) > 0 && int(_loc2_) <= FACE_COUNT)
         {
            var _loc4_:int = int(replaceFaceCount + 1);
            replaceFaceCount = _loc4_;
            if(replaceFaceCount <= INSERT_FACE_MAX_COUNT)
            {
               return this.FLAG;
            }
            return "";
         }
         return "[f" + _loc2_ + "]";
      }
      
      public function getTextWidth() : Number
      {
         if(this._textfield.numLines > 1)
         {
            return this._textfield.textWidth + 5;
         }
         return this._faceCon.width > this._textfield.textWidth ? this._faceCon.width : this._textfield.textWidth + 5;
      }
      
      private function filterFace(param1:Array) : Array
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_].substr(1,-2);
            _loc4_ = int(_loc3_.substr(1));
            if(_loc4_ < 1 && _loc4_ > FACE_COUNT)
            {
               param1.splice(_loc2_,1);
            }
            _loc2_++;
         }
         return param1.slice(0,INSERT_FACE_MAX_COUNT);
      }
   }
}

