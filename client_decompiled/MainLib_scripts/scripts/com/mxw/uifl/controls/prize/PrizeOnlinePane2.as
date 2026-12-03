package com.mxw.uifl.controls.prize
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.events.PrizeWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class PrizeOnlinePane2 extends MUIComponent
   {
      
      private var _icons:Array = [];
      
      private var _prizeDesc:TextArea2;
      
      private var _prizeBtn:MButton3;
      
      private var _titleDesc:TextArea2;
      
      private var _lastWeekPrizeLabel:MGlowLabel;
      
      private var _nowWeekTimeView:MTextInput2;
      
      private var _progressArr:Array = [];
      
      private var _lastWeekTimeView:MTextInput2;
      
      public function PrizeOnlinePane2()
      {
         super();
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:LeafBorder = null;
         var _loc3_:DisplayObject = null;
         var _loc5_:Number = Number(NaN);
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:DisplayObject = null;
         var _loc11_:DisplayObject = null;
         var _loc14_:Sprite = null;
         var _loc15_:DisplayObject = null;
         var _loc16_:TextField = null;
         var _loc17_:TextFormat = null;
         var _loc18_:String = null;
         var _loc19_:PrizeOnlineProgress = null;
         var _loc20_:DisplayObject = null;
         super.createChildren();
         setSize(454,300);
         this._titleDesc = new TextArea2(UIConfig.UI_GREEN);
         this._titleDesc.hasGlow = true;
         this._titleDesc.horizontalAlign = true;
         this._titleDesc.algin = "center";
         this._titleDesc.width = _width;
         this._titleDesc.paddingV = 0;
         this._titleDesc.hasGlow = true;
         this._titleDesc.adjustContent = false;
         this._titleDesc.htmlText = CN.PRIZE_ONLINE_TITLE_STR;
         addChild(this._titleDesc);
         _loc1_ = new LineHPicF();
         _loc1_.width = _width;
         _loc1_.y = 40;
         addChild(_loc1_);
         _loc2_ = new LeafBorder(15);
         _loc2_.setSize(282,255);
         _loc2_.setPosition(4,_loc1_.y + 22);
         addChild(_loc2_);
         _loc3_ = BaseUtil.getLabel2(LangUtilUI.get("UI_74"),80);
         _loc3_.x = _loc2_.x + (_loc2_.width - 80) / 2;
         _loc3_.y = _loc1_.y + 6;
         addChild(_loc3_);
         var _loc4_:Number = _loc2_.x + 3;
         _loc5_ = _loc2_.y + 4;
         _loc6_ = this.getPrizeConfig();
         _loc7_ = 0;
         while(_loc7_ < 3)
         {
            if(_loc7_ > 0)
            {
               _loc20_ = new LineHPicF();
               _loc20_.width = _loc2_.width - 6;
               _loc20_.x = _loc4_;
               _loc20_.y = _loc5_;
               addChild(_loc20_);
            }
            _loc14_ = new MGrid_background();
            _loc14_.width = 54;
            _loc14_.height = 54;
            _loc14_.x = _loc4_ + 3;
            _loc14_.y = _loc5_ + 15;
            addChild(_loc14_);
            _loc15_ = new UISwfMovieClipAgent("UISwf_Prize_Icon",true).mcIgnoreLoading;
            _loc15_.x = 5;
            _loc15_.y = 5;
            _loc14_.addChild(_loc15_);
            _loc16_ = new TextField();
            _loc17_ = new TextFormat();
            _loc17_.size = 12;
            _loc17_.leading = 4;
            _loc16_.defaultTextFormat = _loc17_;
            _loc16_.multiline = _loc16_.wordWrap = true;
            _loc16_.selectable = false;
            _loc16_.width = 200;
            _loc16_.height = 64;
            _loc16_.x = _loc14_.x + _loc14_.width + 15;
            _loc16_.y = _loc14_.y;
            _loc16_.filters = BaseUtil.getGlowFilter();
            addChild(_loc16_);
            _loc18_ = CN.PRIZE_ONLINE_LIST_STR.replace("[t]",_loc6_[_loc7_]["hours"] + "");
            _loc18_ = _loc18_.replace("[q]",_loc6_[_loc7_]["cashbind"] + "");
            _loc16_.htmlText = _loc18_;
            _loc19_ = new PrizeOnlineProgress();
            _loc19_.x = _loc16_.x + 40;
            _loc19_.y = _loc16_.y + 22;
            addChild(_loc19_);
            this._progressArr.push(_loc19_);
            this._icons.push(_loc14_);
            _loc5_ += _loc14_.height + 30;
            _loc7_++;
         }
         this._prizeDesc = new TextArea2();
         this._prizeDesc.paddingH = this._prizeDesc.paddingV = 0;
         this._prizeDesc.leading = 2;
         this._prizeDesc.setSize(170,126);
         this._prizeDesc.hasGlow = true;
         this._prizeDesc.x = _loc2_.x + _loc2_.width + 4;
         this._prizeDesc.y = _loc1_.y + 4;
         addChild(this._prizeDesc);
         this._prizeDesc.htmlText = CN.PRIZE_ONLINE_PANE2_DESC;
         _loc8_ = new LineHPicF();
         _loc8_.width = this._prizeDesc.width;
         _loc8_.x = this._prizeDesc.x;
         _loc8_.y = this._prizeDesc.y + this._prizeDesc.height;
         addChild(_loc8_);
         var _loc9_:MGlowLabel = new MGlowLabel();
         _loc9_.adjustContent = false;
         _loc9_.width = 168;
         _loc9_.setPosition(this._prizeDesc.x,_loc8_.y + 2);
         _loc9_.color = UIConfig.UI_ORANGE;
         _loc9_.text = CN.PRIZE_ONLINE_PANE2_SHANGZHOU_TIME;
         addChild(_loc9_);
         this._lastWeekTimeView = new MTextInput2();
         this._lastWeekTimeView.align = "center";
         this._lastWeekTimeView.x = this._prizeDesc.x;
         this._lastWeekTimeView.width = 90;
         this._lastWeekTimeView.y = _loc9_.y + 22;
         addChild(this._lastWeekTimeView);
         this._lastWeekTimeView.enableInput = false;
         this._prizeBtn = new MButtonF();
         this._prizeBtn.width = UIConfig.btn_width_four;
         this._prizeBtn.text = CN.PRIZE_GET_BTN;
         this._prizeBtn.x = this._lastWeekTimeView.x + this._lastWeekTimeView.width + 2;
         this._prizeBtn.y = this._lastWeekTimeView.y;
         addChild(this._prizeBtn);
         this._prizeBtn.addEventListener(MouseEvent.CLICK,this.getPrizeHandler,false,0,true);
         this._lastWeekPrizeLabel = new MGlowLabel();
         this._lastWeekPrizeLabel.adjustContent = false;
         this._lastWeekPrizeLabel.width = 168;
         this._lastWeekPrizeLabel.setPosition(this._prizeDesc.x,this._lastWeekTimeView.y + this._lastWeekTimeView.height - 2);
         var _loc10_:String = CN.PRIZE_ONLINE_LAST_GET_PRIZE_STR.replace("num","0");
         this._lastWeekPrizeLabel.htmlText = _loc10_.replace("jiang",CN.PRIZE_ONLINE_PANE2_WEI_HUOJIANG);
         addChild(this._lastWeekPrizeLabel);
         _loc11_ = new LineHPicF();
         _loc11_.width = this._prizeDesc.width;
         _loc11_.x = this._prizeDesc.x;
         _loc11_.y = this._lastWeekPrizeLabel.y + 24;
         addChild(_loc11_);
         var _loc12_:MGlowLabel = new MGlowLabel();
         _loc12_.adjustContent = false;
         _loc12_.width = 168;
         _loc12_.setPosition(this._prizeDesc.x,_loc11_.y + 2);
         _loc12_.color = UIConfig.UI_ORANGE;
         _loc12_.text = CN.PRIZE_ONLINE_PANE2_BENZHOU_TIME;
         addChild(_loc12_);
         this._nowWeekTimeView = new MTextInput2();
         this._nowWeekTimeView.align = "center";
         this._nowWeekTimeView.x = this._prizeDesc.x + 20;
         this._nowWeekTimeView.width = 120;
         this._nowWeekTimeView.y = _loc12_.y + 22;
         addChild(this._nowWeekTimeView);
         this._nowWeekTimeView.enableInput = false;
         var _loc13_:MGlowLabel = new MGlowLabel();
         _loc13_.adjustContent = false;
         _loc13_.width = 168;
         _loc13_.setPosition(this._prizeDesc.x,this._nowWeekTimeView.y + this._nowWeekTimeView.height - 2);
         _loc13_.color = UIConfig.UI_GREEN;
         _loc13_.text = CN.PRIZE_ONLINE_PANE2_BENZHOU_JIANGLI_LINGQU;
         addChild(_loc13_);
      }
      
      private function getPrizeHandler(param1:MouseEvent) : void
      {
         var _loc2_:PrizeWindowEvent = new PrizeWindowEvent(PrizeWindowEvent.GET_ONLINE_GIFT);
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function setData(param1:Object) : void
      {
         this._prizeBtn.enabled = param1.gainable;
         var _loc2_:String = CN.PRIZE_ONLINE_LAST_GET_PRIZE_STR.replace("num",param1.lastWeekRMB + "");
         this._lastWeekPrizeLabel.htmlText = _loc2_.replace("jiang",param1.gainable ? "[" + CN.PRIZE_ONLINE_PANE2_WEI_HUOJIANG + "]" : "");
         var _loc3_:Number = param1.currentWeeklineMinutes / 60;
         this._lastWeekTimeView.text = int(param1.lastWeekOnlineMinutes / 60) + CN.BIGUAN_WINDOW_HOUR + (param1.lastWeekOnlineMinutes % 60 == 0 ? "" : param1.lastWeekOnlineMinutes % 60 + CN.BIGUAN_WINDOW_MINUTE);
         this._nowWeekTimeView.text = int(param1.currentWeeklineMinutes / 60) + CN.BIGUAN_WINDOW_HOUR + (param1.currentWeeklineMinutes % 60 == 0 ? "" : param1.currentWeeklineMinutes % 60 + CN.BIGUAN_WINDOW_MINUTE);
         var _loc4_:Object = this.getPrizeConfig();
         var _loc5_:Number = _loc3_ / _loc4_[0]["hours"];
         var _loc6_:Number = _loc3_ / _loc4_[1]["hours"];
         var _loc7_:Number = _loc3_ / _loc4_[2]["hours"];
         if(_loc3_ >= _loc4_[2]["hours"])
         {
            this._icons[0].filters = this._icons[1].filters = this._icons[2].filters = null;
         }
         else if(_loc3_ >= _loc4_[1]["hours"])
         {
            this._icons[0].filters = this._icons[1].filters = null;
            this._icons[2].filters = Style.getDisableFilter();
         }
         else if(_loc3_ >= _loc4_[0]["hours"])
         {
            this._icons[0].filters = null;
            this._icons[1].filters = this._icons[2].filters = Style.getDisableFilter();
         }
         else
         {
            this._icons[0].filters = this._icons[1].filters = this._icons[2].filters = Style.getDisableFilter();
         }
         PrizeOnlineProgress(this._progressArr[0]).percent = _loc5_ > 1 ? 1 : _loc5_;
         PrizeOnlineProgress(this._progressArr[1]).percent = _loc6_ > 1 ? 1 : _loc6_;
         PrizeOnlineProgress(this._progressArr[2]).percent = _loc7_ > 1 ? 1 : _loc7_;
      }
      
      private function getPrizeConfig() : Object
      {
         return ImgUtil.getImg(ImgType.Gift,"monthly");
      }
   }
}

import flash.display.DisplayObject;
import flash.display.Graphics;
import flash.display.Shape;
import flash.display.Sprite;

class PrizeOnlineProgress extends Sprite
{
   
   private var _display:DisplayObject;
   
   private var _bg:DisplayObject;
   
   private var _mask:Shape;
   
   public function PrizeOnlineProgress()
   {
      super();
      this.createView();
   }
   
   private function createView() : void
   {
      this._bg = new OnLineProgress_bg();
      addChild(this._bg);
      this._display = new OnlineProgress_mask();
      addChild(this._display);
      this._mask = new Shape();
      addChild(this._mask);
      this._display.mask = this._mask;
      this.percent = 0;
   }
   
   public function set percent(param1:Number) : void
   {
      param1 = Math.max(0,Math.min(1,param1));
      var _loc2_:Number = this._display.width * param1;
      if(param1 > 0 && _loc2_ < 3)
      {
         _loc2_ = 3;
      }
      var _loc3_:Graphics = this._mask.graphics;
      _loc3_.clear();
      _loc3_.beginFill(0,0);
      _loc3_.drawRect(0,0,_loc2_,this._display.height);
      _loc3_.endFill();
   }
}
