package com.mxw.uifl.controls.familly
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class FamillyBossPrizeTip extends MWindow
   {
      
      private var prizeInfoArr:Array;
      
      private var _expandBtn:MButton3;
      
      private var timer:Timer;
      
      private var _lastTime:int;
      
      private var time:int;
      
      private var timerLabel:MGlowLabel;
      
      private var prizeInfoTf:TextArea2;
      
      public function FamillyBossPrizeTip()
      {
         super();
      }
      
      override public function initWindow() : void
      {
         var _loc1_:TextFormat = null;
         isDrag = false;
         isRespondESCKey = false;
         background = new MessageTipPane2_background();
         Sprite(background).mouseEnabled = false;
         background.height -= 30;
         addChild(background);
         _loc1_ = new TextFormat();
         _loc1_.bold = true;
         _loc1_.size = 16;
         _loc1_.color = UIConfig.UI_RED;
         _loc1_.letterSpacing = 0;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         titleTextField = new TextField();
         addChild(titleTextField);
         title = LangUtil.get("FAMILLYBOSS_TIP_1");
         TextField(titleTextField).setTextFormat(_loc1_);
         this._expandBtn = new BranchButton();
         this._expandBtn.x = background.width - this._expandBtn.width - UIConfig.BORDER_GAP;
         this._expandBtn.y = UIConfig.CONTENT_GAP;
         this._expandBtn.selected = true;
         addChild(this._expandBtn);
         this._expandBtn.addEventListener(MouseEvent.CLICK,this.__onClickhandler,false,0,true);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.bold = false;
         _loc2_.size = 12;
         _loc2_.letterSpacing = 0;
         _loc2_.font = LangUtil.get("COMMON_FONT");
         this.prizeInfoTf = new TextArea2();
         this.prizeInfoTf.hasGlow = true;
         this.prizeInfoTf.leading = 4;
         this.prizeInfoTf.setSize(background.width - 2 * UIConfig.BORDER_GAP,background.height - titleTextField.y + UIConfig.CONTENT_GAP);
         this.prizeInfoTf.setPosition(2 * UIConfig.BORDER_GAP,titleTextField.y + 3 * UIConfig.CONTENT_GAP);
         this.prizeInfoTf.htmlText = LangUtil.get("FAMILLYBOSS_TIP_PRIZE");
         addChild(this.prizeInfoTf);
         this.prizeInfoTf.textFormat = _loc2_;
         this.timerLabel = new MGlowLabel();
         this.timerLabel.adjustContent = false;
         this.timerLabel.width = 200;
         this.timerLabel.height = 20;
         this.timerLabel.color = UIConfig.UI_YELLOW;
         this.timerLabel.setPosition(this.prizeInfoTf.x + 5,210);
         this.timerLabel.text = CN.replaceString(LangUtil.get("FAMILLYBOSS_TIP_3"),"00","00","00");
         addChild(this.timerLabel);
         if(!this.timer)
         {
            this._lastTime = getTimer();
            this.timer = new Timer(1000);
            this.timer.addEventListener(TimerEvent.TIMER,this.onTimer);
         }
      }
      
      private function formatNumber(param1:int) : String
      {
         return param1 > 9 ? String(param1) : "0" + param1 + "";
      }
      
      private function __onClickhandler(param1:MouseEvent) : void
      {
         this._expandBtn.selected = !this._expandBtn.selected;
         if(this._expandBtn.selected)
         {
            this.prizeInfoTf.visible = titleTextField.visible = background.visible = this.timerLabel.visible = true;
         }
         else
         {
            this.prizeInfoTf.visible = titleTextField.visible = background.visible = this.timerLabel.visible = false;
         }
         this.resetExpandBtnPos(this._expandBtn.selected);
      }
      
      private function resetExpandBtnPos(param1:Boolean) : void
      {
         if(param1)
         {
            this._expandBtn.x = background.width - this._expandBtn.width - UIConfig.BORDER_GAP;
            this._expandBtn.y = UIConfig.CONTENT_GAP;
         }
         else
         {
            this._expandBtn.x = UIConfig.BORDER_GAP;
            this._expandBtn.y = UIConfig.CONTENT_GAP;
         }
      }
      
      public function passTimer(param1:int) : void
      {
         this.time = param1;
         this.timer.start();
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(this.time <= 0)
         {
            this.timerLabel.text = LangUtil.get("FAMILLYBOSS_TIP_4");
            this.stopTimer();
            return;
         }
         var _loc2_:Number = getTimer();
         var _loc3_:int = Math.floor((_loc2_ - this._lastTime) / 1000);
         this._lastTime = _loc2_;
         if(_loc3_ >= 1)
         {
            this.time -= _loc3_;
            _loc4_ = this.time / 3600;
            _loc5_ = (this.time - _loc4_ * 3600) / 60;
            _loc6_ = this.time - _loc4_ * 3600 - _loc5_ * 60;
            this.timerLabel.text = CN.replaceString(LangUtil.get("FAMILLYBOSS_TIP_3"),this.formatNumber(_loc4_),this.formatNumber(_loc5_),this.formatNumber(_loc6_));
         }
      }
      
      override protected function onDatReady() : void
      {
         var _loc3_:Object = null;
         var _loc4_:* = undefined;
         var _loc5_:Object = null;
         this.prizeInfoArr = [];
         var _loc1_:String = "";
         var _loc2_:Object = ImgUtil.getImg(ImgType.BangHui,"boss");
         if(_loc2_)
         {
            _loc2_ = ObjectAccessor.getFromObject(_loc2_,["prize"]);
            if(_loc2_)
            {
               for(_loc4_ in _loc2_)
               {
                  _loc5_ = {};
                  _loc5_["round"] = String(_loc4_).substr(5,String(_loc4_).length);
                  _loc5_["exp"] = _loc2_[_loc4_]["exp"];
                  _loc5_["familyMeso"] = _loc2_[_loc4_]["familyMeso"];
                  _loc5_["meso"] = _loc2_[_loc4_]["meso"];
                  this.prizeInfoArr.push(_loc5_);
               }
            }
         }
         this.prizeInfoArr.sortOn("round",Array.NUMERIC);
         for each(_loc3_ in this.prizeInfoArr)
         {
            if(int(_loc3_["round"]) < 10)
            {
               _loc1_ += "  " + _loc3_["round"] + "       " + _loc3_["exp"] + "     " + _loc3_["meso"] + "     " + _loc3_["familyMeso"] + "<br/>";
            }
            else
            {
               _loc1_ += " " + _loc3_["round"] + "       " + _loc3_["exp"] + "    " + _loc3_["meso"] + "    " + _loc3_["familyMeso"] + "<br/>";
            }
         }
         this.prizeInfoTf.htmlText += _loc1_;
         this.prizeInfoTf.htmlText += LangUtil.get("FAMILLYBOSS_TIP_2");
         background.height = this.prizeInfoTf.height + UIConfig.CONTENT_GAP;
      }
      
      private function stopTimer() : void
      {
         if(this.timer)
         {
            this.timer.stop();
            this.timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
         }
      }
   }
}

