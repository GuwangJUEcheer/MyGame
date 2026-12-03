package com.mxw.uifl.controls.rouQuan
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import gs.TweenLite;
   
   public class RouQuanPanel extends MUIComponent
   {
      
      private var buttons:Array = [];
      
      private var _charPosition:Array = [new Point(177,27),new Point(168,33),new Point(168,30),new Point(177,35),new Point(172,24),new Point(160,39),new Point(166,40),new Point(173,26)];
      
      private var _atkBar:MBar;
      
      private var _maskView:Shape;
      
      private var _count:int;
      
      private var _jianMianShangHaiBar:MBar;
      
      private var _walkSpeedBar:MBar;
      
      private var _charImage:MovieClip;
      
      private var _isMyRouQuan:Boolean;
      
      private var _pageComponent:PageComponent;
      
      public var tiShengView:RouQuanTiShengWindow;
      
      private var _fanTanShangHaiBar:MBar;
      
      private var _currentStateLabel:MLabel;
      
      private var _shouLiJianBar:MBar;
      
      private var _attackSpeedBar:MBar;
      
      private var _buttonsPanel:Sprite;
      
      private var _tiShengBtn:MButton3;
      
      private var _descField:TextArea2;
      
      private var _hpBar:MBar;
      
      private var _defBar:MBar;
      
      private var _currentPage:int;
      
      private var _mpBar:MBar;
      
      private var _tooltipBtn:MToolTipText;
      
      private var _stage:int;
      
      public function RouQuanPanel(param1:Boolean)
      {
         super();
         this._isMyRouQuan = param1;
      }
      
      public function hideView() : void
      {
         if(Boolean(this.tiShengView) && Boolean(this.tiShengView.parent))
         {
            this.tiShengView.destroy();
            removeChild(this.tiShengView);
         }
         this.tiShengView = null;
         if(Boolean(this._maskView) && Boolean(this._maskView.parent))
         {
            removeChild(this._maskView);
         }
         this._maskView = null;
      }
      
      private function createJiachengStr(param1:Object) : String
      {
         var _loc3_:Object = null;
         var _loc2_:String = "";
         for each(_loc3_ in param1)
         {
            _loc2_ += "<br/>" + ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPE_EN_NAMES.indexOf(_loc3_.type)] + " +" + _loc3_.value;
         }
         return _loc2_;
      }
      
      private function updateView() : void
      {
         if(Boolean(this._charImage) && Boolean(this._charImage.parent))
         {
            this._buttonsPanel.removeChild(this._charImage);
         }
         this._charImage = new UISwfMovieClipAgent("UISwf_RouQuanChar" + this._currentPage + "_Image",true).mcIgnoreLoading;
         this._charImage.x = this._charPosition[this._currentPage - 1].x + 3;
         this._charImage.y = this._charPosition[this._currentPage - 1].y + 3;
         this._charImage.mouseChildren = this._charImage.mouseEnabled = false;
         this._buttonsPanel.addChild(this._charImage);
         this.updateProp();
      }
      
      private function setPage(param1:int) : void
      {
         if(param1 != this._currentPage && param1 > 0 && param1 < 9)
         {
            this._currentPage = param1;
            this._pageComponent.currentPage = param1;
            this.closeTiShengWindow();
            this.updateView();
         }
      }
      
      public function resetView(param1:int, param2:int) : void
      {
         this.onRouQuan_updateStatus(param1,param2);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc3_:Array = null;
         setSize(421,367);
         setSkin(MPane_background);
         this._buttonsPanel = new Sprite();
         this._buttonsPanel.x = UIConfig.BORDER_GAP;
         this._buttonsPanel.y = UIConfig.BORDER_GAP;
         addChild(this._buttonsPanel);
         _loc1_ = new MPane_background();
         _loc1_.width = 414;
         _loc1_.height = 207;
         this._buttonsPanel.addChild(_loc1_);
         var _loc2_:MovieClip = new UISwfMovieClipAgent("UISwf_RouQuan_Image",true).mcIgnoreLoading;
         _loc2_.x = _loc2_.y = 3;
         this._buttonsPanel.addChild(_loc2_);
         this.buttons.push(this.createRouQuanButton(132,20,1));
         this.buttons.push(this.createRouQuanButton(240,19,2));
         this.buttons.push(this.createRouQuanButton(318,44,3));
         this.buttons.push(this.createRouQuanButton(344,106,4));
         this.buttons.push(this.createRouQuanButton(272,152,5));
         this.buttons.push(this.createRouQuanButton(147,157,6));
         this.buttons.push(this.createRouQuanButton(43,118,7));
         this.buttons.push(this.createRouQuanButton(60,47,8));
         this._currentStateLabel = BaseUtil.getLabel("");
         this._currentStateLabel.width = _loc1_.width;
         this._currentStateLabel.adjustContent = false;
         this._currentStateLabel.setPosition(this._buttonsPanel.x,this._buttonsPanel.y + this._buttonsPanel.height);
         addChild(this._currentStateLabel);
         _loc3_ = LangUtil.get("ROUQUAN_BUTTON_NAMES").split("#");
         this._hpBar = this.createBar(_loc3_[0]);
         this._hpBar.x = 15;
         this._hpBar.y = this._currentStateLabel.y + 20;
         addChild(this._hpBar);
         this._mpBar = this.createBar(_loc3_[1]);
         this._mpBar.x = this._hpBar.x;
         this._mpBar.y = this._hpBar.y + 20;
         addChild(this._mpBar);
         this._atkBar = this.createBar(_loc3_[2]);
         this._atkBar.x = this._hpBar.x;
         this._atkBar.y = this._mpBar.y + 20;
         addChild(this._atkBar);
         this._defBar = this.createBar(_loc3_[3]);
         this._defBar.x = this._hpBar.x;
         this._defBar.y = this._atkBar.y + 20;
         addChild(this._defBar);
         this._attackSpeedBar = this.createBar(_loc3_[4],90);
         this._attackSpeedBar.x = this._hpBar.x + this._hpBar.width + 25;
         this._attackSpeedBar.y = this._hpBar.y;
         addChild(this._attackSpeedBar);
         this._walkSpeedBar = this.createBar(_loc3_[5],90);
         this._walkSpeedBar.x = this._attackSpeedBar.x;
         this._walkSpeedBar.y = this._attackSpeedBar.y + 16;
         addChild(this._walkSpeedBar);
         this._shouLiJianBar = this.createBar(_loc3_[6],90);
         this._shouLiJianBar.x = this._attackSpeedBar.x;
         this._shouLiJianBar.y = this._walkSpeedBar.y + 16;
         addChild(this._shouLiJianBar);
         this._fanTanShangHaiBar = this.createBar(_loc3_[7],90);
         this._fanTanShangHaiBar.x = this._attackSpeedBar.x;
         this._fanTanShangHaiBar.y = this._shouLiJianBar.y + 16;
         addChild(this._fanTanShangHaiBar);
         this._jianMianShangHaiBar = this.createBar(_loc3_[8],90);
         this._jianMianShangHaiBar.x = this._attackSpeedBar.x;
         this._jianMianShangHaiBar.y = this._fanTanShangHaiBar.y + 16;
         addChild(this._jianMianShangHaiBar);
         var _loc4_:DisplayObject = new LineHPicF();
         _loc4_.width = _loc1_.width;
         _loc4_.x = this._buttonsPanel.x;
         _loc4_.y = this._jianMianShangHaiBar.y + 16;
         addChild(_loc4_);
         this._descField = new TextArea2();
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.hasGlow = true;
         this._descField.setSize(306,60);
         this._descField.setPosition(this._hpBar.x,_loc4_.y + 4);
         addChild(this._descField);
         this._tiShengBtn = new MButtonF();
         this._tiShengBtn.width = UIConfig.btn_width_six;
         this._tiShengBtn.x = this._descField.x + this._descField.width;
         this._tiShengBtn.y = this._descField.y;
         this._tiShengBtn.text = LangUtil.get("ROUQUAN_TISHENGBTN_NAME");
         addChild(this._tiShengBtn);
         this._tiShengBtn.addEventListener(MouseEvent.CLICK,this.tiShengRouQuanHandler);
         this._pageComponent = new PageComponent(8,1);
         this._pageComponent.firstAndLastBtnVisible = false;
         this._pageComponent.x = this._tiShengBtn.x - 20;
         this._pageComponent.y = this._tiShengBtn.y + this._tiShengBtn.height;
         addChild(this._pageComponent);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.onSelectedPageHandler);
      }
      
      private function onInEffectend() : void
      {
      }
      
      private function createRouQuanButton(param1:Number, param2:Number, param3:int) : ProgramButton
      {
         var _loc4_:ProgramButton = null;
         _loc4_ = new ProgramButton();
         _loc4_.style = {"upSkin":"UISwf_RouQuanUI_Button" + param3};
         _loc4_.x = param1;
         _loc4_.y = param2;
         _loc4_.name = "" + param3;
         this._buttonsPanel.addChild(_loc4_);
         _loc4_.addEventListener(MouseEvent.CLICK,this.clickRouQuanBtnHandler);
         return _loc4_;
      }
      
      private function onSelectedPageHandler(param1:PageEvent) : void
      {
         this.setPage(param1.currentPage);
      }
      
      private function updateBtnTip() : void
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"RouQuan");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,["stage" + (this._stage + 1)]);
         if(!_loc1_)
         {
            if(this._tooltipBtn)
            {
               this._tooltipBtn.removeTip();
            }
            this._tooltipBtn = null;
            return;
         }
         var _loc2_:String = StringTool.getItemString(_loc1_.stageUp.needItemId);
         var _loc3_:String = _loc1_.name;
         var _loc4_:String = CN.replaceString(LangUtil.get("ROUQUAN_TISHENGBUTTON_TIP"),_loc2_,_loc3_);
         _loc4_ = _loc4_ + this.createJiachengStr(_loc1_.attrs);
         if(!this._tooltipBtn)
         {
            this._tooltipBtn = MToolTipText.createToolTip(API.stage,this._tiShengBtn,_loc4_);
         }
         else
         {
            this._tooltipBtn.text = _loc4_;
         }
      }
      
      private function clickRouQuanBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:int = int((param1.currentTarget as ProgramButton).name);
         this.setPage(_loc2_);
      }
      
      private function tiShengRouQuanHandler(param1:MouseEvent) : void
      {
         var _loc2_:Graphics = null;
         if(!this.tiShengView)
         {
            this.tiShengView = new RouQuanTiShengWindow();
            this.tiShengView.x = -12;
            addChild(this.tiShengView);
            this.tiShengView.closeFun = this.closeTiShengWindow;
            this._maskView = new Shape();
            this._maskView.x = -12;
            this._maskView.y = height - this.tiShengView.height + 8;
            addChild(this._maskView);
            _loc2_ = this._maskView.graphics;
            _loc2_.clear();
            _loc2_.beginFill(0,0);
            _loc2_.drawRect(0,0,this.tiShengView.width,this.tiShengView.height);
            _loc2_.endFill();
            this.tiShengView.mask = this._maskView;
         }
         this.tiShengView.visible = true;
         this.tiShengView.updateView();
         this.tiShengView.y = height + 8;
         TweenLite.to(this.tiShengView,0.6,{
            "y":height - this.tiShengView.height + 8,
            "onComplete":this.onInEffectend
         });
      }
      
      public function onRouQuan_updateStatus(param1:int, param2:int) : void
      {
         this._stage = param1;
         this._stage = this._stage == 0 ? 1 : this._stage;
         this._count = param2;
         if(param1 == this._currentPage)
         {
            this.updateProp();
         }
         else
         {
            this.setPage(param1);
            this.updateButtonState();
            this.updateBtnTip();
         }
      }
      
      private function onOutEffectEnd() : void
      {
         if(this.tiShengView)
         {
            this.tiShengView.destroy();
            this.tiShengView.visible = false;
         }
      }
      
      private function updateProp() : void
      {
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"RouQuan");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,["stage" + this._currentPage]);
         if(!_loc1_)
         {
            return;
         }
         this._currentStateLabel.htmlText = CN.replaceString(LangUtil.get("TONGSHU_WINDOW_CURRENT_JIEDUAN"),_loc1_.name);
         this._hpBar.visible = this._mpBar.visible = this._atkBar.visible = this._defBar.visible = this._walkSpeedBar.visible = this._attackSpeedBar.visible = this._shouLiJianBar.visible = this._fanTanShangHaiBar.visible = this._jianMianShangHaiBar.visible = false;
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,["attrs"]);
         var _loc3_:Dictionary = this._isMyRouQuan ? RouQuanManager.getInstance().rouQuanProps : RouQuanManager.getInstance().getRouQuanProps(this._stage,this._count);
         if(_loc2_)
         {
            for each(_loc5_ in _loc2_)
            {
               _loc6_ = _loc5_["type"];
               _loc7_ = 0;
               if(Boolean(this._stage >= this._currentPage) && Boolean(_loc3_) && Boolean(_loc3_[_loc6_]))
               {
                  _loc7_ += RouQuanPropInfo(_loc3_[_loc6_]).value;
               }
               switch(_loc6_)
               {
                  case "maxhp":
                     this._hpBar.visible = true;
                     this._hpBar.setData(_loc7_,_loc5_["value"]);
                     break;
                  case "maxmp":
                     this._mpBar.visible = true;
                     this._mpBar.setData(_loc7_,_loc5_["value"]);
                     break;
                  case "atk":
                     this._atkBar.visible = true;
                     this._atkBar.setData(_loc7_,_loc5_["value"]);
                     break;
                  case "def":
                     this._defBar.visible = true;
                     this._defBar.setData(_loc7_,_loc5_["value"]);
                     break;
                  case "atkspeed":
                     this._attackSpeedBar.visible = true;
                     this._attackSpeedBar.setData(_loc7_,_loc5_["value"]);
                     break;
                  case "wlkspeed":
                     this._walkSpeedBar.visible = true;
                     this._walkSpeedBar.setData(_loc7_,_loc5_["value"]);
                     break;
                  case "anqi_trigger":
                     this._shouLiJianBar.visible = true;
                     this._shouLiJianBar.setData(_loc7_,_loc5_["value"]);
                     break;
                  case "damage_reflect":
                     this._fanTanShangHaiBar.visible = true;
                     this._fanTanShangHaiBar.setData(_loc7_,_loc5_["value"]);
                     break;
                  case "damage_reduce":
                     this._jianMianShangHaiBar.visible = true;
                     this._jianMianShangHaiBar.setData(_loc7_,_loc5_["value"]);
               }
            }
         }
         var _loc4_:String = StringTool.getItemString(_loc1_.levelUp.itemId);
         this._descField.htmlText = CN.replaceString(LangUtil.get("ROUQUAN_TISHENG_DESC"),_loc4_,_loc1_.levelUp.gain,_loc4_);
         if(this._currentPage < this._stage)
         {
            this._tiShengBtn.text = LangUtil.get("ACTIVITY_COMPELETE_TEXT");
            this._tiShengBtn.enabled = false;
         }
         else if(this._currentPage == this._stage)
         {
            this._tiShengBtn.text = LangUtil.get("ROUQUAN_TISHENGBTN_NAME");
            this._tiShengBtn.enabled = RouQuanManager.getInstance().canTiSheng;
         }
         else
         {
            this._tiShengBtn.text = LangUtil.get("ROUQUAN_TISHENGBTN_NAME");
            this._tiShengBtn.enabled = false;
         }
         if(!this._isMyRouQuan)
         {
            this._tiShengBtn.enabled = false;
         }
      }
      
      public function closeTiShengWindow() : void
      {
         if(this.tiShengView)
         {
            TweenLite.to(this.tiShengView,0.6,{
               "y":height + 8,
               "onComplete":this.onOutEffectEnd
            });
         }
      }
      
      private function createBar(param1:String, param2:Number = 40) : MBar
      {
         var _loc3_:MBar = new MBarExpF();
         _loc3_.labelText = param1;
         addChild(_loc3_);
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.color = UIConfig.UI_ORANGE;
         _loc4_.bold = false;
         _loc4_.font = LangUtil.get("COMMON_FONT");
         _loc3_.labelFormat = _loc4_;
         _loc3_.setLabelWidth(param2);
         return _loc3_;
      }
      
      private function updateButtonState() : void
      {
         var _loc1_:int = this.buttons ? int(this.buttons.length) : 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            if(_loc2_ < this._stage)
            {
               ProgramButton(this.buttons[_loc2_]).filters = null;
            }
            else
            {
               ProgramButton(this.buttons[_loc2_]).filters = [StyleUtil.getGrayFilter()];
            }
            _loc2_++;
         }
      }
   }
}

