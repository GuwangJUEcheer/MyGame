package com.mxw.uifl.controls.jieYin
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.GirdCool;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.rouQuan.RouQuanPropInfo;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import gs.TweenLite;
   
   public class JieYinPanel extends MUIComponent
   {
      
      private var buttons:Array = [];
      
      private var _atkBar:MBar;
      
      private var _count:int;
      
      private var _maskView:Shape;
      
      private var _helpBtn:MButton3;
      
      private var _selectedStage:int = 1;
      
      private var _isMyJieYin:Boolean;
      
      private var coolDownSprite:GirdCool;
      
      private var _loader:UISwfMovieClipAgent;
      
      public var tiShengView:JieYinTiShengWindow;
      
      private var currIndex:Number;
      
      private var zhizhen:MovieClip;
      
      private var currIndexCopy:int;
      
      private var image:UISwfMovieClipAgent;
      
      private var _currentStage:int = 1;
      
      private var _tiShengBtn:MButton3;
      
      private var _buttonsPanel:Sprite;
      
      private var _hpBar:MBar;
      
      private var _defBar:MBar;
      
      private var _mpBar:MBar;
      
      private var _label:MLabel;
      
      private var _tooltipBtns:Array = [];
      
      private var skin:Sprite;
      
      private var _stage:int;
      
      public function JieYinPanel(param1:Boolean)
      {
         super();
         this._isMyJieYin = param1;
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
      
      private function onOutEffectEnd() : void
      {
         if(this.tiShengView)
         {
            this.tiShengView.destroy();
            this.tiShengView.visible = false;
         }
      }
      
      private function clickJieYinBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         for each(_loc2_ in this.buttons)
         {
            _loc2_.bg.glow.visible = false;
         }
         param1.currentTarget.bg.glow.visible = true;
         _loc3_ = this.buttons.indexOf(param1.currentTarget as MovieClip);
         this.setStage(_loc3_ + 1);
      }
      
      public function resetView(param1:int, param2:int) : void
      {
         this.onJieYin_updateStatus(param1,param2);
      }
      
      override protected function createChildren() : void
      {
         setSize(421,367);
         setSkin(MPane_background);
         this._buttonsPanel = new Sprite();
         this._buttonsPanel.x = UIConfig.BORDER_GAP;
         this._buttonsPanel.y = UIConfig.BORDER_GAP;
         addChild(this._buttonsPanel);
         this.image = new UISwfMovieClipAgent("UISwf_JieYin_Image",true);
         addChild(this.image.mcIgnoreLoading);
         if(this.image.content)
         {
            this.onComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            this.image.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onComplete);
         }
         this._label = BaseUtil.getLabel(LangUtil.get("JIEYIN_LABEL1"));
         this._label.width = 414;
         this._label.adjustContent = false;
         this._label.setPosition(this._buttonsPanel.x,293);
         addChild(this._label);
         var _loc1_:Array = LangUtil.get("JIEYIN_BUTTON_NAMES").split("#");
         this._hpBar = this.createBar(_loc1_[0]);
         this._hpBar.x = 25;
         this._hpBar.y = this._label.y + 18;
         addChild(this._hpBar);
         this._mpBar = this.createBar(_loc1_[1]);
         this._mpBar.x = this._hpBar.x;
         this._mpBar.y = this._hpBar.y + 18;
         addChild(this._mpBar);
         this._atkBar = this.createBar(_loc1_[2]);
         this._atkBar.x = this._hpBar.x + this._hpBar.width + 25;
         this._atkBar.y = this._hpBar.y;
         addChild(this._atkBar);
         this._defBar = this.createBar(_loc1_[3]);
         this._defBar.x = this._atkBar.x;
         this._defBar.y = this._mpBar.y;
         addChild(this._defBar);
         this._tiShengBtn = new MButtonF();
         this._tiShengBtn.width = UIConfig.btn_width_four;
         this._tiShengBtn.x = _width - this._tiShengBtn.width >> 1;
         this._tiShengBtn.y = this._defBar.y + 15;
         this._tiShengBtn.text = LangUtil.get("JIEYIN_TISHENGBTN_NAME");
         addChild(this._tiShengBtn);
         this._tiShengBtn.addEventListener(MouseEvent.CLICK,this.tiShengJieYinHandler);
         this._helpBtn = new MButtonF();
         this._helpBtn.width = UIConfig.btn_width_four;
         this._helpBtn.x = _width - this._helpBtn.width - 20;
         this._helpBtn.y = this._buttonsPanel.y + 5;
         this._helpBtn.text = LangUtil.get("JIEYIN_HELPBTN_NAME");
         addChild(this._helpBtn);
         this._helpBtn.addEventListener(MouseEvent.CLICK,this.helpBtnHandler);
      }
      
      private function tiShengJieYinHandler(param1:MouseEvent) : void
      {
         var _loc2_:Graphics = null;
         if(!this.tiShengView)
         {
            this.tiShengView = new JieYinTiShengWindow();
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
      
      public function onJieYin_updateStatus(param1:int, param2:int) : void
      {
         this._stage = param1;
         this._stage = this._stage == 0 ? 1 : this._stage;
         this._count = param2;
         if(param1 == this._selectedStage)
         {
            this.updateProp();
         }
         else
         {
            this.setStage(param1);
         }
         if(this.buttons.length > 1)
         {
            this.updateButtonState();
            this.updateBtnTip();
            this.updateCoolSprite(param2);
         }
      }
      
      private function onInEffectend() : void
      {
      }
      
      public function updateCoolSprite(param1:int) : void
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"JieYin");
         _loc2_ = ObjectAccessor.getFromObject(_loc2_,["stages","stage" + this._stage,"stageUp"]);
         if(_loc2_)
         {
            if(!this.coolDownSprite)
            {
               this.coolDownSprite = new GirdCool(6710886,0.8,45,45,false);
               addChild(this.coolDownSprite);
               this.coolDownSprite.mouseChildren = this.coolDownSprite.mouseEnabled = false;
            }
            this.coolDownSprite.x = this.buttons[this._stage - 1].x - 20;
            this.coolDownSprite.y = this.buttons[this._stage - 1].y - 20;
            this.coolDownSprite.setCoolDown(param1,_loc2_.needPointCnt);
         }
      }
      
      private function onComplete(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc4_:MovieClip = null;
         if(param1)
         {
            ProgressView.hideProgress(this);
         }
         if(this.image.content)
         {
            this.image.mcIgnoreLoading.x = this.image.mcIgnoreLoading.y = 3;
            this.zhizhen = this.image.content["zhizhen"];
            this.zhizhen.rotation = 90;
            _loc2_ = 1;
            while(_loc2_ <= 12)
            {
               _loc3_ = "btn" + _loc2_;
               _loc4_ = this.image.content[_loc3_];
               this.buttons.push(_loc4_);
               _loc4_.bg.glow.visible = false;
               _loc4_.buttonMode = _loc4_.useHandCursor = true;
               _loc4_.addEventListener(MouseEvent.CLICK,this.clickJieYinBtnHandler);
               _loc2_++;
            }
            this.updateButtonState();
            this.updateBtnTip();
            this.updateZhiZhen(JieYinManager.getInstance().currentJieYinStage);
            this.updateCoolSprite(JieYinManager.getInstance().jieYinCount);
         }
      }
      
      private function setStage(param1:int) : void
      {
         if(param1 != this._selectedStage && param1 > 0 && param1 < 13)
         {
            this._selectedStage = param1;
            this.closeTiShengWindow();
            this.updateProp();
         }
      }
      
      private function updateProp() : void
      {
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"JieYin");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,["stages","stage" + this._selectedStage]);
         if(!_loc1_)
         {
            return;
         }
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,["attrs"]);
         var _loc3_:Dictionary = this._isMyJieYin ? JieYinManager.getInstance().jieYinProps : JieYinManager.getInstance().getJieYinProps(this._stage,this._count);
         if(_loc2_)
         {
            for each(_loc4_ in _loc2_)
            {
               _loc5_ = _loc4_["type"];
               _loc6_ = 0;
               if(Boolean(this._stage >= this._selectedStage) && Boolean(_loc3_) && Boolean(_loc3_[_loc5_]))
               {
                  _loc6_ += RouQuanPropInfo(_loc3_[_loc5_]).value;
               }
               switch(_loc5_)
               {
                  case "maxhp":
                     this._hpBar.setData(_loc6_,_loc4_["value"]);
                     break;
                  case "maxmp":
                     this._mpBar.setData(_loc6_,_loc4_["value"]);
                     break;
                  case "atk":
                     this._atkBar.setData(_loc6_,_loc4_["value"]);
                     break;
                  case "def":
                     this._defBar.setData(_loc6_,_loc4_["value"]);
               }
            }
         }
         if(this._selectedStage < this._stage)
         {
            this._tiShengBtn.text = LangUtil.get("ACTIVITY_COMPELETE_TEXT");
            this._tiShengBtn.enabled = false;
         }
         else if(this._selectedStage == this._stage)
         {
            this._tiShengBtn.text = LangUtil.get("JIEYIN_TISHENGBTN_NAME");
            this._tiShengBtn.enabled = JieYinManager.getInstance().canTiSheng;
         }
         else
         {
            this._tiShengBtn.text = LangUtil.get("JIEYIN_TISHENGBTN_NAME");
            this._tiShengBtn.enabled = false;
         }
         if(!this._isMyJieYin)
         {
            this._tiShengBtn.enabled = false;
         }
      }
      
      private function updateBtnTip() : void
      {
         var _loc3_:MToolTipText = null;
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc1_:int = int(this.buttons.length);
         var _loc2_:int = 1;
         while(_loc2_ <= _loc1_)
         {
            _loc4_ = ImgUtil.getImg(ImgType.Buff,"JieYin");
            _loc4_ = ObjectAccessor.getFromObject(_loc4_,[_loc2_]);
            if(!_loc4_)
            {
               if(_loc3_)
               {
                  _loc3_.removeTip();
                  _loc3_ = null;
                  return;
               }
            }
            _loc5_ = _loc4_.buffName;
            _loc6_ = this.createStateString(_loc2_);
            _loc7_ = this.createQianTiString(_loc2_);
            _loc8_ = _loc4_.buffDesc;
            _loc9_ = CN.replaceString(LangUtil.get("JIEYIN_BUTTON_TIP"),_loc5_,_loc6_,_loc7_,_loc8_);
            if(!this._tooltipBtns[_loc2_ - 1])
            {
               _loc3_ = MToolTipText.createToolTip(API.stage,this.buttons[_loc2_ - 1],_loc9_);
               this._tooltipBtns.push(_loc3_);
            }
            else
            {
               this._tooltipBtns[_loc2_ - 1].text = _loc9_;
            }
            _loc2_++;
         }
      }
      
      private function createStateString(param1:int) : String
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"JieYin");
         _loc2_ = ObjectAccessor.getFromObject(_loc2_,["stages","stage" + param1,"stageUp"]);
         var _loc3_:String = "";
         if(_loc2_)
         {
            if(param1 > this._stage)
            {
               _loc3_ = LangUtil.get("JIEYIN_STATE1");
            }
            else if(param1 < this._stage)
            {
               _loc3_ = LangUtil.get("JIEYIN_STATE3");
            }
            else if(param1 == this._stage)
            {
               _loc3_ = LangUtil.get("JIEYIN_STATE2");
               if(this._stage == 12 && this._count == _loc2_.needPointCnt)
               {
                  _loc3_ = LangUtil.get("JIEYIN_STATE3");
               }
               _loc3_ += "(" + this._count + "/" + _loc2_.needPointCnt + ")";
            }
         }
         return _loc3_;
      }
      
      private function createQianTiString(param1:int) : String
      {
         var _loc3_:Object = null;
         var _loc2_:String = "";
         if(param1 > 1)
         {
            _loc3_ = ImgUtil.getImg(ImgType.Buff,"JieYin");
            _loc3_ = ObjectAccessor.getFromObject(_loc3_,[param1 - 1]);
            _loc2_ = CN.replaceString(LangUtil.get("JIEYIN_QIANTI2"),_loc3_.buffName);
         }
         else
         {
            _loc2_ = LangUtil.get("JIEYIN_QIANTI1");
         }
         return _loc2_;
      }
      
      private function helpBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:FamillyPopUpWindow = FamillyPopUpWindow.popUpWindow(LangUtil.get("JIEYIN_HELP_CONTENT"),null,null,null,null,LangUtil.get("DIALOG_BTN_STOP_DIALOG"));
         _loc2_.windowWidth = 360;
         _loc2_.title = LangUtil.get("JIEYIN_HELPBTN_NAME");
      }
      
      public function updateZhiZhen(param1:int) : void
      {
         if(this.zhizhen)
         {
            this.zhizhen.rotation = (param1 - 1) * 30 + 90;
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
      
      private function updateButtonState() : void
      {
         var _loc2_:int = 0;
         var _loc1_:int = this.buttons ? int(this.buttons.length) : 0;
         if(this.buttons[this._stage - 1])
         {
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               if(_loc2_ < this._stage)
               {
                  this.buttons[_loc2_].filters = [];
               }
               else
               {
                  this.buttons[_loc2_].filters = [StyleUtil.getGrayFilter()];
               }
               this.buttons[_loc2_].bg.glow.visible = false;
               _loc2_++;
            }
            if(_loc1_ > 1)
            {
               this.buttons[this._stage - 1].bg.glow.visible = true;
            }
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
   }
}

