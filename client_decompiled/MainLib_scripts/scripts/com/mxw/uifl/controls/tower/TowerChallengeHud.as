package com.mxw.uifl.controls.tower
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class TowerChallengeHud extends Sprite
   {
      
      private static const TEXT_COLOR:uint = 16748800;
      
      private var _elapsedTf:TextField;
      
      private var _bestTf:TextField;
      
      private var _statusTf:TextField;
      
      private var _continueBtn:MButton3;
      
      private var _exitBtn:MButton3;
      
      private var _timer:Timer;
      
      private var _requestTimer:Timer;
      
      private var _lastTick:Number = 0;
      
      private var _elapsedSec:int = 0;
      
      private var _prepareSec:int = 0;
      
      private var _level:int = 0;
      
      private var _bestMs:int = 0;
      
      private var _nextLevel:int = 0;
      
      private var _canContinue:Boolean = false;
      
      private var _requesting:Boolean = false;
      
      public function TowerChallengeHud()
      {
         super();
         this.mouseEnabled = false;
         this.mouseChildren = true;
         this.createUI();
      }
      
      private function createUI() : void
      {
         this._elapsedTf = this.createLine(0);
         this._bestTf = this.createLine(20);
         this._statusTf = this.createLine(40);
         this._continueBtn = BaseUtil.getButton("继续挑战",this.onClickContinue);
         this._continueBtn.isScale9Grid = false;
         this._continueBtn.width = 120;
         this._continueBtn.x = 0;
         this._continueBtn.y = 66;
         this._continueBtn.visible = false;
         addChild(this._continueBtn);
         this._exitBtn = BaseUtil.getButton("退出挑战",this.onClickExit);
         this._exitBtn.isScale9Grid = false;
         this._exitBtn.width = 120;
         this._exitBtn.x = 0;
         this._exitBtn.y = 98;
         addChild(this._exitBtn);
         this._timer = new Timer(1000);
         this._timer.addEventListener(TimerEvent.TIMER,this.onTimer);
         this._requestTimer = new Timer(4000,1);
         this._requestTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onRequestTimeout);
      }
      
      private function createLine(param1:Number) : TextField
      {
         var tf:TextField = new TextField();
         tf.x = 0;
         tf.y = param1;
         tf.width = 360;
         tf.height = 20;
         tf.mouseEnabled = false;
         tf.selectable = false;
         tf.autoSize = TextFieldAutoSize.LEFT;
         tf.defaultTextFormat = new TextFormat("宋体",12,TEXT_COLOR,null,null,null,null,null,TextFormatAlign.LEFT);
         tf.textColor = TEXT_COLOR;
         tf.filters = BaseUtil.getGlowFilter();
         addChild(tf);
         return tf;
      }
      
      public function startChallenge(level:int, bestMs:int, prepareSec:int = 0) : void
      {
         this._level = level;
         this._bestMs = bestMs > 0 ? bestMs : 0;
         this._elapsedSec = 0;
         this._prepareSec = prepareSec > 0 ? prepareSec : 0;
         this._nextLevel = 0;
         this._canContinue = false;
         this._requesting = false;
         this.stopRequestTimer();
         this._continueBtn.visible = false;
         this._continueBtn.enabled = true;
         this._continueBtn.text = "继续挑战";
         this._exitBtn.visible = true;
         this._exitBtn.enabled = true;
         this._exitBtn.text = "退出挑战";
         this._lastTick = getTimer();
         this.refreshTexts();
         if(this._timer)
         {
            this._timer.reset();
            this._timer.start();
         }
      }
      
      public function showClearResult(level:int, elapsedMs:int, bestMs:int, canContinue:Boolean, nextLevel:int) : void
      {
         this._level = level;
         this._elapsedSec = elapsedMs > 0 ? int(elapsedMs / 1000) : this._elapsedSec;
         this._bestMs = bestMs > 0 ? bestMs : this._bestMs;
         this._prepareSec = 0;
         this._canContinue = canContinue && nextLevel > 0;
         this._nextLevel = this._canContinue ? nextLevel : 0;
         this._requesting = false;
         this.stopRequestTimer();
         this.stopTimer();
         this.refreshTexts();
         this._continueBtn.visible = this._canContinue;
         this._continueBtn.enabled = this._canContinue;
         this._exitBtn.visible = true;
         this._exitBtn.enabled = true;
         this._exitBtn.text = "退出挑战";
         if(this._canContinue)
         {
            this._continueBtn.text = "继续挑战";
         }
      }
      
      public function hideHud() : void
      {
         this.stopTimer();
         this.stopRequestTimer();
         this._canContinue = false;
         this._nextLevel = 0;
         this._prepareSec = 0;
         this._requesting = false;
         this._continueBtn.visible = false;
         this._exitBtn.visible = false;
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      public function destroy() : void
      {
         this.hideHud();
         if(this._timer)
         {
            this._timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
            this._timer = null;
         }
         if(this._requestTimer)
         {
            this._requestTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onRequestTimeout);
            this._requestTimer = null;
         }
         if(this._continueBtn)
         {
            this._continueBtn.removeEventListener(MouseEvent.CLICK,this.onClickContinue);
         }
         if(this._exitBtn)
         {
            this._exitBtn.removeEventListener(MouseEvent.CLICK,this.onClickExit);
         }
      }
      
      private function stopTimer() : void
      {
         if(this._timer && this._timer.running)
         {
            this._timer.stop();
         }
      }
      
      private function startRequestTimer() : void
      {
         if(this._requestTimer)
         {
            this._requestTimer.reset();
            this._requestTimer.start();
         }
      }
      
      private function stopRequestTimer() : void
      {
         if(this._requestTimer)
         {
            this._requestTimer.reset();
         }
      }
      
      private function onRequestTimeout(param1:TimerEvent) : void
      {
         this._requesting = false;
         this._continueBtn.enabled = this._canContinue;
         this._continueBtn.text = "继续挑战";
         this._exitBtn.enabled = true;
         this._exitBtn.text = "退出挑战";
         this.refreshTexts();
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var used:int = 0;
         var now:Number = getTimer();
         var delta:int = Math.floor((now - this._lastTick) / 1000);
         if(delta < 1)
         {
            return;
         }
         this._lastTick = now;
         if(this._prepareSec > 0)
         {
            used = Math.min(delta,this._prepareSec);
            this._prepareSec -= used;
            delta -= used;
         }
         if(delta > 0)
         {
            this._elapsedSec += delta;
         }
         this.refreshTexts();
      }
      
      private function refreshTexts() : void
      {
         this._elapsedTf.text = "本层已用时间：" + this.formatHms(this._elapsedSec);
         if(this._bestMs > 0)
         {
            this._bestTf.text = "本层最快用时：" + this.formatHms(int(this._bestMs / 1000));
         }
         else
         {
            this._bestTf.text = "本层最快用时：暂无";
         }
         if(this._canContinue)
         {
            this._statusTf.text = "本层挑战成功！请继续下一层，或退出通天塔。";
         }
         else if(this._prepareSec > 0)
         {
            this._statusTf.text = "下一层怪物将在 " + this._prepareSec + " 秒后出现，请做好准备。";
         }
         else
         {
            this._statusTf.text = "第 " + this._level + " 层挑战中，击败全部敌人即可通关。";
         }
      }
      
      private function formatHms(totalSec:int) : String
      {
         if(totalSec < 0)
         {
            totalSec = 0;
         }
         var h:int = int(totalSec / 3600);
         var m:int = int(totalSec % 3600 / 60);
         var s:int = totalSec % 60;
         return this.pad2(h) + ":" + this.pad2(m) + ":" + this.pad2(s);
      }
      
      private function pad2(n:int) : String
      {
         return n < 10 ? "0" + n : String(n);
      }
      
      private function onClickContinue(param1:MouseEvent) : void
      {
         if(!this._canContinue || this._nextLevel <= 0 || this._requesting)
         {
            return;
         }
         this._requesting = true;
         this._continueBtn.enabled = false;
         this._continueBtn.text = "进入中...";
         this._exitBtn.enabled = false;
         this.startRequestTimer();
         try
         {
            API.client.requestTowerChallenge(this._nextLevel);
         }
         catch(e:Error)
         {
            stopRequestTimer();
            _requesting = false;
            _continueBtn.enabled = true;
            _continueBtn.text = "继续挑战";
            _exitBtn.enabled = true;
         }
      }
      
      private function onClickExit(param1:MouseEvent) : void
      {
         if(this._requesting)
         {
            return;
         }
         this._requesting = true;
         this._continueBtn.enabled = false;
         this._exitBtn.enabled = false;
         this._exitBtn.text = "退出中...";
         this.startRequestTimer();
         try
         {
            API.client.requestTowerExit();
         }
         catch(e:Error)
         {
            stopRequestTimer();
            _requesting = false;
            _continueBtn.enabled = _canContinue;
            _exitBtn.enabled = true;
            _exitBtn.text = "退出挑战";
         }
      }
   }
}

