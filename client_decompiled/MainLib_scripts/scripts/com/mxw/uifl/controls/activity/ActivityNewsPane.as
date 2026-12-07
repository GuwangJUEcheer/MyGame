package com.mxw.uifl.controls.activity
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class ActivityNewsPane extends Sprite
   {
      
      private var background3:Sprite;
      
      private var sourceContainer:Sprite;
      
      private var _width:int;
      
      private var newsScrollPane:ScrollPane;
      
      private var _height:int;
      
      public function ActivityNewsPane(param1:int, param2:int)
      {
         super();
         this._width = param1;
         this._height = param2;
         this.createUI(param1,param2);
         this.initDat();
      }
      
      private function createTF(param1:String) : TextField
      {
         var _loc3_:TextField = null;
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.leading = 4;
         _loc2_.align = TextFormatAlign.LEFT;
         _loc3_ = new TextField();
         _loc3_.setTextFormat(_loc2_);
         _loc3_.defaultTextFormat = _loc2_;
         _loc3_.selectable = false;
         _loc3_.mouseWheelEnabled = false;
         _loc3_.textColor = 16777215;
         _loc3_.width = this._width - 45;
         _loc3_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_.multiline = true;
         _loc3_.wordWrap = true;
         _loc3_.htmlText = param1;
         _loc3_.filters = BaseUtil.getGlowFilter();
         return _loc3_;
      }
      
      private function initDat() : void
      {
         if(API.client)
         {
            API.client.requestNews();
         }
      }
      
      public function setNewsData(param1:String, param2:String, param3:Array) : void
      {
         while(this.sourceContainer.numChildren > 0)
         {
            this.sourceContainer.removeChildAt(0);
         }
         var _loc4_:int = 0;
         var _loc5_:TextField = this.createTF(param1);
         this.sourceContainer.addChild(_loc5_);
         _loc4_ += _loc5_.height;
         var _loc6_:TextField = this.createTF(param2);
         _loc6_.y = _loc4_;
         this.sourceContainer.addChild(_loc6_);
         _loc4_ += _loc6_.height;
         var _loc7_:int = Boolean(param3) ? int(param3.length) : 0;
         var _loc14_:int = 0;
         while(_loc14_ < _loc7_)
         {
            var _loc12_:TextField = this.createTF(_loc14_ + 1 + "：");
            var _loc13_:TextField = this.createTF(param3[_loc14_]);
            _loc13_.x = _loc12_.textWidth - 4;
            _loc12_.y = _loc13_.y = _loc4_;
            _loc4_ += _loc13_.height;
            this.sourceContainer.addChild(_loc12_);
            this.sourceContainer.addChild(_loc13_);
            _loc14_++;
         }
         this.sourceContainer.graphics.clear();
         this.sourceContainer.graphics.beginFill(0,0);
         this.sourceContainer.graphics.drawRect(0,0,this._width - 30,_loc4_);
         this.sourceContainer.graphics.endFill();
         this.newsScrollPane.update();
      }
      
      private function createUI(param1:int, param2:int) : void
      {
         this.background3 = new MPane_background();
         this.background3.width = param1;
         this.background3.height = param2;
         addChild(this.background3);
         this.sourceContainer = new Sprite();
         this.newsScrollPane = new ScrollPane();
         this.newsScrollPane.source = this.sourceContainer;
         this.newsScrollPane.width = param1 - 15;
         this.newsScrollPane.height = param2 - 15;
         this.newsScrollPane.x = 5;
         this.newsScrollPane.y = 5;
         addChild(this.newsScrollPane);
         this.newsScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
      }
   }
}

