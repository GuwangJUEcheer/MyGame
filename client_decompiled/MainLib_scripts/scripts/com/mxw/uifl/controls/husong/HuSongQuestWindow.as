package com.mxw.uifl.controls.husong
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import fl.data.DataProvider;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class HuSongQuestWindow extends UIWindow
   {
      
      private var clearTime:int;
      
      private var hsComboBox:MComboBox;
      
      private var curLevelBg:Sprite;
      
      private var ruleTf:MGlowLabel;
      
      private var descTfArea:TextArea2;
      
      private var hsCheckBox:MCheckBox;
      
      private var zqTf:MGlowLabel;
      
      private var _freeRefushCntTf:MGlowLabel;
      
      private var startBtn:MButton3;
      
      private var addHpTf:MGlowLabel;
      
      private var autoRefesh:Boolean;
      
      private var timeTf:MGlowLabel;
      
      private var toolTip:MToolTip;
      
      private var prizeCells:Array;
      
      private var expTf:MGlowLabel;
      
      private var refurbishBtn:MButton3;
      
      private var curLevelTf:MGlowLabel;
      
      private var oldIndex:int;
      
      public function HuSongQuestWindow()
      {
         super(578,342,true);
         title = LangUtil.get("HUSONG_WINDOW_TITLE");
      }
      
      private function autoHankdler(param1:MouseEvent) : void
      {
         this.hsComboBox.enabled = this.hsCheckBox.selected;
         this.autoRefesh = this.hsCheckBox.selected;
      }
      
      private function refurbishXinJian(param1:MouseEvent) : void
      {
         HuSongQuestManager.getInstance().clickRefushBtn = true;
         HuSongQuestManager.getInstance().requestRefurbishLevel();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         HuSongQuestManager.getInstance().clickRefushBtn = false;
         this.autoRefesh = false;
         this.destroy();
         super.onCloseBtnClick(param1);
      }
      
      private function stopAuto() : Boolean
      {
         var _loc1_:String = "";
         var _loc2_:Boolean = false;
         if(HuSongQuestManager.getInstance().isMaxStart())
         {
            _loc2_ = true;
            _loc1_ = LangUtil.get("HUSONG_REFUSH_TIP_1");
         }
         else if(this.autoRefesh == false)
         {
            _loc2_ = true;
         }
         else if(this.hsComboBox.selectedIndex == HuSongQuestManager.MAXSTART - HuSongQuestManager.getInstance().richDegree)
         {
            _loc2_ = true;
            _loc1_ = LangUtil.get("HUSONG_REFUSH_TIP_2");
         }
         else if(HuSongQuestManager.getInstance().showRefreshWindow)
         {
            _loc2_ = true;
         }
         API.ui.addNotice(_loc1_);
         return _loc2_;
      }
      
      override protected function createChildren() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc7_:Sprite = null;
         var _loc13_:HuSongItemCell = null;
         setContentBgPos(UIConfig.CONTENT_GAP,30);
         var _loc1_:Sprite = new MPane_background();
         addChild(_loc1_);
         _loc1_.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         _loc1_.height = 169;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + UIConfig.BORDER_GAP;
         _loc2_ = 95;
         _loc3_ = _loc1_.y + _loc1_.height;
         var _loc4_:int = _contentBg.x + UIConfig.BORDER_GAP;
         var _loc5_:Sprite = new MPane_background();
         addChild(_loc5_);
         _loc5_.width = 207;
         _loc5_.x = _loc4_;
         var _loc6_:Sprite = new MPane_background();
         addChild(_loc6_);
         _loc6_.width = 184;
         _loc6_.x = _loc5_.x + _loc5_.width + UIConfig.TEXT_GAP;
         _loc7_ = new MPane_background();
         addChild(_loc7_);
         _loc7_.width = 157;
         _loc7_.x = _loc6_.x + _loc6_.width + UIConfig.TEXT_GAP;
         _loc5_.height = _loc6_.height = _loc7_.height = _loc2_;
         _loc5_.y = _loc6_.y = _loc7_.y = _loc3_;
         _loc4_ = _loc1_.x + UIConfig.BORDER_GAP;
         _loc3_ = _loc1_.y + UIConfig.BORDER_GAP;
         var _loc8_:int = _loc1_.width - UIConfig.CONTENT_GAP * 2;
         var _loc9_:int = 25;
         this.curLevelBg = new ListSeparator_background2() as Sprite;
         this.curLevelBg.width = _loc8_;
         this.curLevelBg.height = _loc9_;
         this.curLevelBg.x = _loc4_;
         this.curLevelBg.y = _loc3_;
         addChild(this.curLevelBg);
         this.curLevelTf = new MGlowLabel();
         addChild(this.curLevelTf);
         this.curLevelTf.setSize(this.curLevelBg.width - UIConfig.BORDER_GAP,20);
         this.curLevelTf.setPosition(this.curLevelBg.x + UIConfig.BORDER_GAP,this.curLevelBg.y + UIConfig.TEXT_GAP);
         this.curLevelTf.adjustContent = false;
         this.curLevelTf.align = "center";
         this.curLevelTf.htmlText = LangUtil.get("HUSONG_CURRLEVEL");
         this.prizeCells = [];
         var _loc10_:uint = 0;
         while(_loc10_ < 5)
         {
            _loc13_ = new HuSongItemCell();
            _loc13_.selected = false;
            _loc13_.x = _loc10_ * 106 + _loc4_ + 10;
            _loc13_.y = _loc3_ + this.curLevelBg.height + 10;
            _loc13_.setData(_loc10_);
            addChild(_loc13_);
            this.prizeCells.push(_loc13_);
            _loc10_++;
         }
         this.descTfArea = new TextArea2();
         addChild(this.descTfArea);
         this.descTfArea.setSize(_loc5_.width - UIConfig.CONTENT_GAP,_loc5_.height - 2 * UIConfig.CONTENT_GAP);
         this.descTfArea.setPosition(_loc5_.x + UIConfig.CONTENT_GAP,_loc5_.y + UIConfig.CONTENT_GAP);
         this.descTfArea.adjustContent = false;
         this.descTfArea.hasGlow = true;
         this.descTfArea.paddingH = 0;
         this.descTfArea.leading = 4;
         this.descTfArea.htmlText = LangUtil.get("HUSONG_MIXIN_DESC");
         this.ruleTf = new MGlowLabel();
         addChild(this.ruleTf);
         this.ruleTf.setSize(UIConfig.btn_width_four,20);
         this.ruleTf.setPosition(_loc5_.x + _loc5_.width - this.ruleTf.width - UIConfig.TEXT_GAP,_loc5_.y + _loc5_.height - this.ruleTf.height - 2 * UIConfig.CONTENT_GAP);
         this.ruleTf.adjustContent = false;
         this.ruleTf.align = "center";
         this.ruleTf.text = LangUtil.get("HUSONG_RULE_TF");
         this.ruleTf.color = UIConfig.UI_BLUE;
         this.ruleTf.underline = true;
         this.ruleTf.useHandCursor = this.ruleTf.buttonMode = true;
         this.toolTip = MToolTipText.createToolTip(API.stage,this.ruleTf,LangUtil.get("HUSONG_RULE_DESC"));
         this.timeTf = new MGlowLabel();
         addChild(this.timeTf);
         this.timeTf.setSize(_loc6_.width - UIConfig.BORDER_GAP,20);
         this.timeTf.setPosition(_loc6_.x + UIConfig.BORDER_GAP,_loc6_.y + UIConfig.CONTENT_GAP);
         this.timeTf.adjustContent = false;
         this.timeTf.align = "left";
         this.timeTf.htmlText = LangUtil.get("HUSONG_PRIZE_VIEW_TIME");
         this.expTf = new MGlowLabel();
         addChild(this.expTf);
         this.expTf.setSize(_loc6_.width - UIConfig.BORDER_GAP,20);
         this.expTf.setPosition(_loc6_.x + UIConfig.BORDER_GAP,this.timeTf.y + 20);
         this.expTf.adjustContent = false;
         this.expTf.align = "left";
         this.expTf.htmlText = LangUtil.get("HUSONG_PRIZE_VIEW_EXP");
         this.zqTf = new MGlowLabel();
         addChild(this.zqTf);
         this.zqTf.setSize(_loc6_.width / 2 - 20,20);
         this.zqTf.setPosition(_loc6_.x + 65,this.expTf.y + 20);
         this.zqTf.adjustContent = false;
         this.zqTf.htmlText = LangUtil.get("HUSONG_PRIZE_VIEW_ZQ");
         this.zqTf.align = "left";
         this.addHpTf = new MGlowLabel();
         addChild(this.addHpTf);
         this.addHpTf.setSize(_loc6_.width - UIConfig.BORDER_GAP,20);
         this.addHpTf.setPosition(_loc6_.x + UIConfig.BORDER_GAP,this.zqTf.y + 20);
         this.addHpTf.adjustContent = false;
         this.addHpTf.align = "left";
         this.addHpTf.htmlText = LangUtil.get("HUSONG_PRIZE_VIEW_ADDHP");
         this.refurbishBtn = new MButtonF();
         addChild(this.refurbishBtn);
         this.refurbishBtn.width = UIConfig.btn_width_four;
         this.refurbishBtn.text = LangUtil.get("HUSONG_REFRESH_BTN");
         this.refurbishBtn.addEventListener(MouseEvent.CLICK,this.refurbishXinJian,false,0,true);
         this.refurbishBtn.x = _loc7_.x + (_loc7_.width - this.refurbishBtn.width) / 2;
         this.refurbishBtn.y = _loc7_.y + 2 * UIConfig.CONTENT_GAP;
         this.hsCheckBox = new MCheckBoxF();
         this.hsCheckBox.text = LangUtil.get("HUSONG_CHECK_TXT");
         this.hsCheckBox.x = _loc7_.x + UIConfig.CONTENT_GAP;
         this.hsCheckBox.y = this.refurbishBtn.y + this.refurbishBtn.height + UIConfig.CONTENT_GAP;
         addChild(this.hsCheckBox);
         this.hsCheckBox.addEventListener(MouseEvent.CLICK,this.autoHankdler,false,0,true);
         this.hsComboBox = new MComboBox();
         var _loc11_:Array = LangUtil.get("HUSONG_PINZHI_NAME").split("#");
         _loc11_.reverse();
         this.hsComboBox.dataProvider = new DataProvider(_loc11_);
         this.hsComboBox.width = 60;
         this.hsComboBox.height = 20;
         this.hsComboBox.x = this.hsCheckBox.x + this.hsCheckBox.width + UIConfig.TEXT_GAP;
         this.hsComboBox.y = this.hsCheckBox.y;
         this.hsComboBox.enabled = this.hsCheckBox.selected;
         addChild(this.hsComboBox);
         var _loc12_:MGlowLabel = new MGlowLabel();
         _loc12_.adjustContent = false;
         _loc12_.width = 60;
         _loc12_.x = this.hsComboBox.x + this.hsComboBox.width;
         _loc12_.y = this.hsComboBox.y;
         _loc12_.text = LangUtil.get("HUSONG_COMBOBOX_TXT");
         addChild(_loc12_);
         this._freeRefushCntTf = new MGlowLabel();
         addChild(this._freeRefushCntTf);
         this._freeRefushCntTf.setSize(_loc7_.width - UIConfig.BORDER_GAP,20);
         this._freeRefushCntTf.setPosition(_loc7_.x + UIConfig.BORDER_GAP,this.hsComboBox.y + 20);
         this._freeRefushCntTf.adjustContent = false;
         this._freeRefushCntTf.align = "center";
         this.startBtn = new MButtonF();
         addChild(this.startBtn);
         this.startBtn.width = UIConfig.btn_width_four;
         this.startBtn.text = LangUtil.get("HUSONG_START_BTN");
         this.startBtn.addEventListener(MouseEvent.CLICK,this.kaiQiHuSong,false,0,true);
         this.startBtn.x = (_width - this.startBtn.width) / 2;
         this.startBtn.y = _height - this.startBtn.height - UIConfig.CONTENT_GAP;
      }
      
      public function autoRefurbish() : void
      {
         if(this.hsCheckBox.selected)
         {
            clearTimeout(this.clearTime);
            if(this.stopAuto())
            {
               return;
            }
            this.clearTime = setTimeout(this.refurbishXinJian,1000,null);
         }
      }
      
      private function kaiQiHuSong(param1:MouseEvent) : void
      {
         HuSongQuestManager.getInstance().clickRefushBtn = false;
         this.autoRefesh = false;
         HuSongQuestManager.getInstance().startHuSong();
      }
      
      public function updateview(param1:int) : void
      {
         this.refurbishBtn.enabled = !HuSongQuestManager.getInstance().isInHuSong;
         this.startBtn.enabled = HuSongQuestManager.getInstance().isCanStartQuest();
         if(HuSongQuestManager.getInstance().isInHuSong)
         {
            this.startBtn.text = LangUtil.get("FOUND_ROAD");
         }
         var _loc2_:int = param1 >= this.prizeCells.length ? int(this.prizeCells.length - 1) : param1;
         _loc2_ = Math.max(_loc2_,0);
         HuSongItemCell(this.prizeCells[this.oldIndex]).selected = false;
         HuSongItemCell(this.prizeCells[_loc2_]).selected = true;
         this.oldIndex = _loc2_;
         this.curLevelTf.htmlText = CN.replaceString(LangUtil.get("HUSONG_CURRLEVEL"),HuSongItemCell(this.prizeCells[_loc2_]).titleTxt);
         var _loc3_:int = HuSongQuestManager.getInstance().husongTime;
         var _loc4_:int = HuSongQuestManager.getInstance().curQuestExp;
         var _loc5_:int = HuSongQuestManager.getInstance().curQuestZq;
         var _loc6_:int = HuSongQuestManager.getInstance().curAddHp;
         this.timeTf.htmlText = CN.replaceString(LangUtil.get("HUSONG_PRIZE_VIEW_TIME"),_loc3_);
         this.expTf.htmlText = CN.replaceString(LangUtil.get("HUSONG_PRIZE_VIEW_EXP"),_loc4_);
         this.zqTf.htmlText = CN.replaceString(LangUtil.get("HUSONG_PRIZE_VIEW_ZQ"),_loc5_);
         this.addHpTf.htmlText = CN.replaceString(LangUtil.get("HUSONG_PRIZE_VIEW_ADDHP"),_loc6_);
         var _loc7_:int = HuSongQuestManager.getInstance().refresh_count;
         var _loc8_:int = HuSongQuestManager.getInstance().freeRefurbishCnt;
         _loc7_ = _loc7_ > _loc8_ ? _loc8_ : _loc7_;
         this._freeRefushCntTf.htmlText = CN.replaceString(LangUtil.get("HUSONG_FREE_REFUSH_CNT"),_loc8_ - _loc7_);
      }
      
      public function destroy() : void
      {
         var _loc1_:HuSongItemCell = null;
         this.startBtn.removeEventListener(MouseEvent.CLICK,this.kaiQiHuSong);
         for each(_loc1_ in this.prizeCells)
         {
            _loc1_.destroy();
            removeChild(_loc1_);
            _loc1_ = null;
         }
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
   }
}

