package com.mxw.uifl.controls
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.data.enums.BeginUIEffectType;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   
   public class GuideTipPane extends MWindow
   {
      
      public static const ARROW_DIRECTION_LEFT:int = 0;
      
      public static const ARROW_DIRECTION_RIGHT:int = 1;
      
      public static const ARROW_DIRECTION_TOP:int = 2;
      
      public static const ARROW_DIRECTION_DOWN:int = 3;
      
      private static const TYPES:Array = [BeginUIEffectType.SEARCH_NPC,BeginUIEffectType.FINISH_TASK,BeginUIEffectType.ACCEPT_TASK,BeginUIEffectType.TASK_TALK,BeginUIEffectType.TASK_DETAIL,BeginUIEffectType.NPC_SHOP,BeginUIEffectType.MOB_TASK,BeginUIEffectType.FIRST_ATTACK,BeginUIEffectType.FIRST_DROP,BeginUIEffectType.FIRST_PICKUP];
      
      private static const TYPE_EN_NAME:Array = ["SEARCH_NPC","FINISH_TASK","ACCEPT_TASK","TASK_TALK","TASK_DETAIL","NPC_SHOP","MOB_TASK","FIRST_ATTACK","FIRST_DROP","FIRST_PICKUP"];
      
      private var contentText:TextField;
      
      private var _width:int;
      
      private var arrow:MovieClip;
      
      private var _height:int;
      
      private var _arrowDirection:int;
      
      private var format:TextFormat;
      
      private var _type:int = -1;
      
      public function GuideTipPane()
      {
         super();
         this.createUI();
         startDragY = background.height;
      }
      
      public static function hasLevelTip(param1:int) : Boolean
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"LevelUpTutorial");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,[param1 + ""]);
         return _loc3_ ? true : false;
      }
      
      public static function isShowTip(param1:int) : Boolean
      {
         var _loc6_:Array = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"BeginerTutorial");
         var _loc3_:Dictionary = new Dictionary();
         var _loc4_:int = 0;
         _loc4_ = 0;
         while(_loc4_ < 100)
         {
            if(!_loc2_.hasOwnProperty(_loc4_ + ""))
            {
               break;
            }
            _loc3_[_loc2_[_loc4_ + ""].type] = _loc2_[_loc4_ + ""];
            _loc4_++;
         }
         var _loc5_:Object = _loc3_[TYPE_EN_NAME[0]];
         if((Boolean(_loc5_)) && Boolean(_loc5_.sourceId))
         {
            _loc6_ = [];
            _loc4_ = 0;
            while(_loc4_ < 100)
            {
               if(!_loc5_.sourceId.hasOwnProperty(_loc4_ + ""))
               {
                  break;
               }
               _loc6_.push(int(_loc5_.sourceId[_loc4_ + ""]));
               _loc4_++;
            }
            if(_loc6_.indexOf(param1) != -1)
            {
               return true;
            }
         }
         return false;
      }
      
      public function setTextData(param1:String) : void
      {
         this.contentText.htmlText = param1;
         this.drawLayout();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         var _loc2_:GuideTipPaneEvent = new GuideTipPaneEvent(GuideTipPaneEvent.CLOSE);
         dispatchEvent(_loc2_);
      }
      
      override public function get width() : Number
      {
         return this._width;
      }
      
      private function createUI() : void
      {
         background = new MessageTipPane2_background();
         Sprite(background).mouseEnabled = false;
         closeBtn = new MWindowCloseBtnF();
         this.format = new TextFormat();
         this.format.leading = 3;
         this.format.color = 16777215;
         this.contentText = new TextField();
         this.contentText.setTextFormat(this.format);
         this.contentText.defaultTextFormat = this.format;
         this.contentText.selectable = false;
         this.contentText.autoSize = TextFieldAutoSize.LEFT;
         this.contentText.filters = BaseUtil.getGlowFilter();
         this.contentText.multiline = true;
         this.contentText.selectable = false;
         addChild(background);
         addChild(closeBtn);
         addChild(this.contentText);
         closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseBtnClick,false,0,true);
      }
      
      public function setUpLevelTipData(param1:int) : void
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"LevelUpTutorial");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,[param1 + ""]);
         if(_loc3_)
         {
            this.contentText.htmlText = _loc3_ as String;
         }
         else
         {
            this.contentText.htmlText = CN.replaceString(CN.GUIDETIPPANE_UPGRADE,param1);
         }
         this.drawLayout();
      }
      
      public function drawLayout() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         this.contentText.x = 11;
         this.contentText.y = 27;
         background.width = this.contentText.width + this.contentText.x + this.contentText.y;
         background.height = this.contentText.height + this.contentText.x + this.contentText.y;
         closeBtn.x = Math.round(background.width - closeBtn.width - 5);
         closeBtn.y = 5;
         if(this.arrow)
         {
            _loc1_ = this.arrow.width > 1 ? this.arrow.width : 50;
            _loc2_ = this.arrow.height > 1 ? this.arrow.height : 50;
            switch(this._arrowDirection)
            {
               case ARROW_DIRECTION_LEFT:
                  this.arrow.x = -_loc1_ - 5;
                  this._width = background.width + _loc1_ + 5;
                  this._height = background.height;
                  break;
               case ARROW_DIRECTION_RIGHT:
                  this.arrow.x = background.width + _loc1_ + 5;
                  this._width = background.width + _loc1_ + 5;
                  this._height = background.height;
                  break;
               case ARROW_DIRECTION_TOP:
                  this.arrow.y = -_loc1_ - 5;
                  this._width = background.width;
                  this._height = background.height + _loc1_ + 5;
                  break;
               case ARROW_DIRECTION_DOWN:
                  this.arrow.x = background.width - _loc1_;
                  this.arrow.y = background.height + _loc2_ + 5;
                  this._width = background.width;
                  this._height = background.height + _loc1_ + 5;
            }
         }
         else
         {
            this._width = background.width;
            this._height = background.height;
         }
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function setDefaultTipData(param1:int, param2:int) : void
      {
         var _loc3_:int = TYPES.indexOf(param1);
         if(_loc3_ != -1)
         {
            this._type = param1;
            this._arrowDirection = param2;
            this.contentText.htmlText = CN.TYPE_CN_CONTENT[_loc3_];
            if(param2 != -1)
            {
               this.arrow = new UISwfMovieClipAgent("UISwf_Guide_ArrowAnimationF",true).mcIgnoreLoading;
               this.arrow.mouseEnabled = this.arrow.mouseChildren = false;
               switch(param2)
               {
                  case ARROW_DIRECTION_LEFT:
                     this.arrow.scaleY = -1;
                     this.arrow.rotation = 90;
                     break;
                  case ARROW_DIRECTION_RIGHT:
                     this.arrow.rotation = 90;
                     break;
                  case ARROW_DIRECTION_DOWN:
                     this.arrow.scaleY = -1;
               }
               addChild(this.arrow);
            }
            this.drawLayout();
         }
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
   }
}

