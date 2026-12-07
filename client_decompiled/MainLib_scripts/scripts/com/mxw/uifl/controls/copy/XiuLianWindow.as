package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DepthManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.data.DataProvider;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class XiuLianWindow extends UIWindow
   {
      
      public static const COPY_ID:int = 9;
      
      private static const EXPANDED_W:Number = 560;
      
      private static const DETAIL_W:Number = 860;
      
      private static const EXPANDED_H:Number = 292;
      
      private static const COLLAPSED_W:Number = 170;
      
      private static const COLLAPSED_H:Number = 30;
      
      private var _mobOptions:Array = [{
         "mobId":5400099,
         "name":"宇智波斑"
      },{
         "mobId":2100022,
         "name":"BOSS雷影"
      },{
         "mobId":2100023,
         "name":"BOSS水影"
      },{
         "mobId":5600253,
         "name":"BOSS药师兜"
      }];
      
      private var _timeOptions:Array = [30,60,120];
      
      private var _selectedMobIndex:int = 0;
      
      private var _selectedTimeIndex:int = 1;
      
      private var _isRunning:Boolean = false;
      
      private var _content:Sprite;
      
      private var _expandBtn:MButton3;
      
      private var _mobCombo:MComboBox;
      
      private var _timeTf:TextField;
      
      private var _totalDamageTf:TextField;
      
      private var _dpsTf:TextField;
      
      private var _maxHitTf:TextField;
      
      private var _usedTimeTf:TextField;
      
      private var _remainTimeTf:TextField;
      
      private var _stillCheckBox:MCheckBox;
      
      private var _summonBtn:MButton3;
      
      private var _clearBtn:MButton3;
      
      private var _startBtn:MButton3;
      
      private var _collapseBtn:MButton3;
      
      private var _detailBtn:MButton3;
      
      private var _finishBtn:MButton3;
      
      private var _clearDataBtn:MButton3;
      
      private var _timePrevBtn:MButton3;
      
      private var _timeNextBtn:MButton3;
      
      private var _isCollapsed:Boolean = false;
      
      private var _showDetails:Boolean = false;
      
      private var _hasSummonedMonster:Boolean = false;
      
      private var _totalDamageValue:Number = 0;
      
      private var _dpsValue:Number = 0;
      
      private var _maxHitValue:Number = 0;
      
      private var _usedSecondsValue:int = 0;
      
      private var _remainSecondsValue:int = 60;
      
      private var _characterDamageTf:TextField;
      
      private var _anQiDamageTf:TextField;
      
      private var _reflectDamageTf:TextField;
      
      private var _detailPanel:Sprite;
      
      private var _characterDamageValue:Number = 0;
      
      private var _anQiDamageValue:Number = 0;
      
      private var _reflectDamageValue:Number = 0;
      
      public function XiuLianWindow()
      {
         super(EXPANDED_W,EXPANDED_H,false);
         windowName = UIConfig.XIULIAN_WINDOW;
         isDrag = false;
         isRespondESCKey = false;
         isDestroy = false;
         x = 8;
         y = 88;
      }
      
      override protected function createChildren() : void
      {
         title = "修炼场设置";
         closeBtn.visible = false;
         this._content = new Sprite();
         addChild(this._content);
         this.drawPanels();
         this.createTexts();
         this.createControls();
         this.createExpandButton();
         this.refreshView();
      }
      
      private function drawPanels() : void
      {
         this._content.addChild(this.createRect(18,44,214,214,1712936,6908265));
         this._content.addChild(this.createRect(244,44,298,214,1712936,6908265));
         this._detailPanel = new Sprite();
         this._detailPanel.addChild(this.createRect(552,44,290,214,1712936,6908265));
         this._detailPanel.visible = false;
         this._content.addChild(this._detailPanel);
      }
      
      private function createTexts() : void
      {
         this._content.addChild(this.createGlow("训练目标",14,UIConfig.UI_ORANGE,28,52,120));
         this._content.addChild(this.createGlow("测试时长",14,UIConfig.UI_ORANGE,28,110,120));
         this._content.addChild(this.createGlow("战斗统计",14,UIConfig.UI_ORANGE,258,52,120));
         var desc:TextField = this.createField(258,76,248,24,12,13421772,false);
         desc.text = "实时显示伤害、DPS、最高伤害";
         this._content.addChild(desc);
         this._timeTf = this.createField(96,136,80,22,14,16777215,true);
         this._content.addChild(this._timeTf);
         this._totalDamageTf = this.createField(258,110,248,22,13,16777215,false);
         this._content.addChild(this._totalDamageTf);
         this._dpsTf = this.createField(258,138,248,22,13,16777215,false);
         this._content.addChild(this._dpsTf);
         this._maxHitTf = this.createField(258,166,248,22,13,16777215,false);
         this._content.addChild(this._maxHitTf);
         this._remainTimeTf = this.createField(258,194,248,22,13,16777215,false);
         this._content.addChild(this._remainTimeTf);
         this._usedTimeTf = this.createField(258,222,248,22,13,16777215,false);
         this._content.addChild(this._usedTimeTf);
         this._detailPanel.addChild(this.createGlow("伤害详情",14,UIConfig.UI_ORANGE,566,52,120));
         var detailDesc:TextField = this.createField(566,76,238,24,12,13421772,false);
         detailDesc.text = "区分角色、手里剑、反弹伤害";
         this._detailPanel.addChild(detailDesc);
         this._characterDamageTf = this.createField(566,112,238,22,13,16777215,false);
         this._detailPanel.addChild(this._characterDamageTf);
         this._anQiDamageTf = this.createField(566,146,238,22,13,16777215,false);
         this._detailPanel.addChild(this._anQiDamageTf);
         this._reflectDamageTf = this.createField(566,180,238,22,13,16777215,false);
         this._detailPanel.addChild(this._reflectDamageTf);
      }
      
      private function createControls() : void
      {
         this._mobCombo = new MComboBox();
         this._mobCombo.x = 28;
         this._mobCombo.y = 76;
         this._mobCombo.width = 184;
         this._mobCombo.height = 22;
         this._mobCombo.dataProvider = new DataProvider(["宇智波斑","BOSS雷影","BOSS水影","BOSS药师兜"]);
         this._mobCombo.addEventListener(Event.CHANGE,this.onMobChange,false,0,true);
         this._content.addChild(this._mobCombo);
         this._stillCheckBox = new MCheckBoxF();
         this._stillCheckBox.x = 28;
         this._stillCheckBox.y = 160;
         this._stillCheckBox.text = "召唤怪物不移动";
         this._stillCheckBox.textColor = 16774632;
         this._stillCheckBox.selected = true;
         this._content.addChild(this._stillCheckBox);
         this._timePrevBtn = this.createButton("-",30,24,28,132,this.onTimePrev);
         this._timeNextBtn = this.createButton("+",30,24,182,132,this.onTimeNext);
         this._summonBtn = this.createButton("召唤",88,30,28,188,this.onSummon);
         this._clearBtn = this.createButton("清除",88,30,124,188,this.onClear);
         this._startBtn = this.createButton("开始测试",184,30,28,224,this.onStart);
         this._collapseBtn = this.createButton("收起窗口",88,24,164,262,this.onCollapseBtnClick);
         this._detailBtn = this.createButton("伤害详情",88,24,260,262,this.onDetailBtnClick);
         this._clearDataBtn = this.createButton("清理数据",88,24,356,262,this.onClearDataBtnClick);
         this._finishBtn = this.createButton("结束修炼",88,24,452,262,this.onFinishBtnClick);
      }
      
      private function createExpandButton() : void
      {
         this._expandBtn = new BranchButton();
         this._expandBtn.selected = true;
         this._expandBtn.x = width - this._expandBtn.width - 6;
         this._expandBtn.y = 4;
         this._expandBtn.addEventListener(MouseEvent.CLICK,this.toggleCollapsed,false,0,true);
         addChild(this._expandBtn);
      }
      
      private function createButton(text:String, w:Number, h:Number, px:Number, py:Number, click:Function) : MButton3
      {
         var btn:MButton3 = new MButtonF();
         btn.isScale9Grid = false;
         btn.width = w;
         btn.height = h;
         btn.text = text;
         btn.x = px;
         btn.y = py;
         btn.addEventListener(MouseEvent.CLICK,click,false,0,true);
         this._content.addChild(btn);
         return btn;
      }
      
      private function createGlow(text:String, size:int, color:uint, px:Number, py:Number, w:Number) : MGlowLabel
      {
         var label:MGlowLabel = new MGlowLabel();
         label.color = color;
         label.text = text;
         label.setSize(w,20);
         label.setPosition(px,py);
         return label;
      }
      
      private function createField(px:Number, py:Number, w:Number, h:Number, size:int, color:uint, bold:Boolean) : TextField
      {
         var format:TextFormat = new TextFormat(CN.COMMON_FONT,size,color,bold);
         var tf:TextField = new TextField();
         tf.defaultTextFormat = format;
         tf.setTextFormat(format);
         tf.x = px;
         tf.y = py;
         tf.width = w;
         tf.height = h;
         tf.selectable = false;
         tf.mouseEnabled = false;
         tf.filters = BaseUtil.getGlowFilter();
         return tf;
      }
      
      private function createRect(px:Number, py:Number, w:Number, h:Number, fill:uint, line:uint) : Shape
      {
         var s:Shape = new Shape();
         s.x = px;
         s.y = py;
         s.graphics.lineStyle(1,line);
         s.graphics.beginFill(fill,0.95);
         s.graphics.drawRoundRect(0,0,w,h,8,8);
         s.graphics.endFill();
         return s;
      }
      
      private function onMobChange(param1:Event) : void
      {
         this._selectedMobIndex = this._mobCombo.selectedIndex;
         this.refreshView();
      }
      
      private function onTimePrev(param1:MouseEvent) : void
      {
         this._selectedTimeIndex = (this._selectedTimeIndex + this._timeOptions.length - 1) % this._timeOptions.length;
         this.refreshView();
      }
      
      private function onTimeNext(param1:MouseEvent) : void
      {
         this._selectedTimeIndex = (this._selectedTimeIndex + 1) % this._timeOptions.length;
         this.refreshView();
      }
      
      private function onSummon(param1:MouseEvent) : void
      {
         API.client.requestXiuLianAction(1,{
            "copyId":COPY_ID,
            "mobId":this.currentMobId,
            "stayStill":this._stillCheckBox.selected
         });
      }
      
      private function onClear(param1:MouseEvent) : void
      {
         API.client.requestXiuLianAction(2,{"copyId":COPY_ID});
      }
      
      private function onStart(param1:MouseEvent) : void
      {
         API.client.requestXiuLianAction(3,{
            "copyId":COPY_ID,
            "mobId":this.currentMobId,
            "duration":this.currentDuration,
            "stayStill":this._stillCheckBox.selected
         });
      }
      
      private function onCollapseBtnClick(param1:MouseEvent) : void
      {
         this.toggleCollapsed(null);
      }
      
      private function onFinishBtnClick(param1:MouseEvent) : void
      {
         API.ui.content.hideXiuLianWindow();
         API.client.requestXiuLianAction(4,{"copyId":COPY_ID});
      }
      
      private function onDetailBtnClick(param1:MouseEvent) : void
      {
         this._showDetails = !this._showDetails;
         this.refreshLayout();
      }
      
      private function onClearDataBtnClick(param1:MouseEvent) : void
      {
         if(this._isRunning)
         {
            return;
         }
         API.client.requestXiuLianAction(5,{"copyId":COPY_ID});
      }
      
      private function toggleCollapsed(param1:MouseEvent) : void
      {
         this._isCollapsed = !this._isCollapsed;
         this._expandBtn.selected = !this._isCollapsed;
         this._content.visible = !this._isCollapsed;
         this.refreshLayout();
         if(!this._isCollapsed)
         {
            DepthManager.bringToTop(this);
         }
      }
      
      public function resetStats() : void
      {
         this._isRunning = false;
         this._totalDamageValue = 0;
         this._dpsValue = 0;
         this._maxHitValue = 0;
         this._usedSecondsValue = 0;
         this._remainSecondsValue = this.currentDuration;
         this._hasSummonedMonster = false;
         this._characterDamageValue = 0;
         this._anQiDamageValue = 0;
         this._reflectDamageValue = 0;
         this.refreshView();
      }
      
      public function setRunning(param1:Boolean) : void
      {
         this._isRunning = param1;
         this.refreshView();
      }
      
      public function updateStats(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param1.hasOwnProperty("selectedMobId"))
         {
            this.syncMobSelection(int(param1.selectedMobId));
         }
         if(param1.hasOwnProperty("stayStill"))
         {
            this._stillCheckBox.selected = Boolean(param1.stayStill);
         }
         if(param1.hasOwnProperty("hasSummonedMonster"))
         {
            this._hasSummonedMonster = Boolean(param1.hasSummonedMonster);
         }
         this._totalDamageValue = Number(param1.totalDamage);
         this._dpsValue = Number(param1.dps);
         this._maxHitValue = Number(param1.maxHit);
         this._characterDamageValue = Number(param1.characterDamage);
         this._anQiDamageValue = Number(param1.anQiDamage);
         this._reflectDamageValue = Number(param1.reflectDamage);
         this._usedSecondsValue = int(param1.usedSeconds);
         this._remainSecondsValue = int(param1.remainSeconds);
         this._isRunning = Boolean(param1.running);
         this.refreshView();
      }
      
      public function showCollapsedSummary(param1:String) : void
      {
         title = param1 == null || param1 == "" ? "修炼场设置" : param1;
      }
      
      private function syncMobSelection(param1:int) : void
      {
         var i:int = 0;
         while(i < this._mobOptions.length)
         {
            if(int(this._mobOptions[i].mobId) == param1)
            {
               this._selectedMobIndex = i;
               break;
            }
            i++;
         }
      }
      
      private function refreshView() : void
      {
         if(this._mobCombo.selectedIndex != this._selectedMobIndex)
         {
            this._mobCombo.selectedIndex = this._selectedMobIndex;
         }
         if(!this._isRunning && this._usedSecondsValue == 0 && this._totalDamageValue == 0 && this._dpsValue == 0 && this._maxHitValue == 0)
         {
            this._remainSecondsValue = this.currentDuration;
         }
         this._timeTf.text = String(this.currentDuration) + " 秒";
         this._totalDamageTf.text = "总伤害: " + this.formatDamageNumber(this._totalDamageValue);
         this._dpsTf.text = "DPS: " + this.formatDamageNumber(this._dpsValue);
         this._maxHitTf.text = "最高单次: " + this.formatDamageNumber(this._maxHitValue);
         this._characterDamageTf.text = "角色技能/普攻: " + this.formatDamageNumber(this._characterDamageValue);
         this._anQiDamageTf.text = "手里剑伤害: " + this.formatDamageNumber(this._anQiDamageValue);
         this._reflectDamageTf.text = "反弹伤害: " + this.formatDamageNumber(this._reflectDamageValue);
         this._remainTimeTf.text = "剩余时间: " + this._remainSecondsValue + "秒";
         this._usedTimeTf.text = "已用时间: " + this._usedSecondsValue;
         this._startBtn.text = !this._isRunning ? "开始测试" : "测试中";
         this._summonBtn.enabled = !this._hasSummonedMonster;
         this._startBtn.enabled = !this._isRunning;
         this._clearBtn.enabled = this._hasSummonedMonster;
         this._clearDataBtn.enabled = !this._isRunning;
      }
      
      private function refreshLayout() : void
      {
         if(this._isCollapsed)
         {
            this.setSize(COLLAPSED_W,COLLAPSED_H);
            this._detailPanel.visible = false;
            this._expandBtn.x = width - this._expandBtn.width - 4;
         }
         else
         {
            this.setSize(this._showDetails ? DETAIL_W : EXPANDED_W,EXPANDED_H);
            this._detailPanel.visible = this._showDetails;
            this._detailBtn.text = this._showDetails ? "收起详情" : "伤害详情";
            this._expandBtn.x = width - this._expandBtn.width - 6;
         }
         this._expandBtn.y = 4;
      }
      
      public function get currentMobId() : int
      {
         return int(this._mobOptions[this._selectedMobIndex].mobId);
      }
      
      public function get currentDuration() : int
      {
         return int(this._timeOptions[this._selectedTimeIndex]);
      }
      
      private function formatDamageNumber(param1:Number) : String
      {
         var intValue:Number = Math.floor(param1);
         var full:String = this.addThousands(intValue);
         var wan:Number = intValue / 10000;
         return full + "(" + wan.toFixed(1) + "万)";
      }
      
      private function addThousands(param1:Number) : String
      {
         var value:String = String(int(param1));
         var result:String = "";
         var count:int = 0;
         var i:int = value.length - 1;
         while(i >= 0)
         {
            result = value.charAt(i) + result;
            if(++count % 3 == 0 && i > 0)
            {
               result = "," + result;
            }
            i--;
         }
         return result;
      }
   }
}

