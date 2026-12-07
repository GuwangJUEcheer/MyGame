package com.mxw.uifl.controls.huodong.chunjiehuodong
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.chunjiehuodong.KillDaSheWanInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class KillDaSheWanPanel extends MUIComponent
   {
      
      private var _selfKillCnt:int;
      
      private var _rankList:Array;
      
      private var _killCells:Array;
      
      private var _selfKillCntLabel:MGlowLabel;
      
      private var _prize_1_Label:MGlowLabel;
      
      private var _prize_2_Label:MGlowLabel;
      
      private var _prize_3_Label:MGlowLabel;
      
      private var _btn:MButton3;
      
      private var _selfInfoBg:Sprite;
      
      private var _prizeLabel:MGlowLabel;
      
      private var _rankTitleLabel:Sprite;
      
      private var _rankLabel:MGlowLabel;
      
      private var _nameLabel:MGlowLabel;
      
      private var _killCnt:MGlowLabel;
      
      private var _rankTitleBg:Sprite;
      
      private const LIST_LEN:int = 11;
      
      private var _prizeBg:Sprite;
      
      private var _huoDouRule:TextArea2;
      
      private var _selfRankLabel:MGlowLabel;
      
      public function KillDaSheWanPanel(param1:Array, param2:int)
      {
         this._rankList = param1;
         this._selfKillCnt = param2;
         super();
      }
      
      public function updateSelfInfo(param1:Array, param2:int) : void
      {
         var _loc3_:int = this.getSelfRank(param1);
         if(_loc3_ == -1)
         {
            this._selfRankLabel.text = LangUtil.get("RANK_MY_RANK_NOT_ENOUGH");
         }
         else
         {
            this._selfRankLabel.text = _loc3_.toString();
         }
         if(param2 < 0)
         {
            param2 = 0;
         }
         this._selfKillCntLabel.text = param2.toString();
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         ChunJieHuoDongManager.getInstance().requestGetKillDaSheWanPrize();
      }
      
      public function updateRankList(param1:Array) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:KillDaSheWanInfo = null;
         var _loc4_:KillSheCell = null;
         param1.sortOn("cnt",Array.NUMERIC);
         param1.reverse();
         this._killCells = [];
         _loc2_ = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            _loc4_ = new KillSheCell();
            _loc4_.updateInfo(_loc2_ + 1,_loc3_.chrName,_loc3_.cnt);
            _loc4_.x = this._rankTitleBg.x;
            _loc4_.y = this._rankTitleBg.y + 37 + (_loc2_ + 1) * 25;
            addChild(_loc4_);
            this._killCells.push(_loc4_);
            _loc2_++;
         }
      }
      
      private function initList() : void
      {
         var _loc3_:Sprite = null;
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_ChunJieHuoDong_rankcellbg") as Class;
         var _loc2_:int = 1;
         while(_loc2_ < this.LIST_LEN)
         {
            if(_loc2_ % 2 != 0)
            {
               _loc3_ = new _loc1_() as Sprite;
               _loc3_.x = this._rankTitleBg.x;
               _loc3_.y = this._rankTitleBg.y + 35 + _loc2_ * 25;
               addChild(_loc3_);
            }
            _loc2_++;
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc4_:int = 0;
         var _loc6_:int = 0;
         setSize(481,314);
         var _loc1_:Sprite = new MPane_background();
         _loc1_.width = 215;
         _loc1_.height = 314;
         addChild(_loc1_);
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_titleBg") as Class;
         this._rankTitleBg = new _loc2_() as Sprite;
         this._rankTitleBg.width = 211;
         this._rankTitleBg.x = 2;
         addChild(this._rankTitleBg);
         var _loc3_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_ChunJieHuoDong_ranktitle") as Class;
         this._rankTitleLabel = new _loc3_() as Sprite;
         this._rankTitleLabel.x = this._rankTitleBg.x + (this._rankTitleBg.width - this._rankTitleLabel.width) / 2;
         this._rankTitleLabel.y = 2;
         addChild(this._rankTitleLabel);
         _loc4_ = 20;
         var _loc5_:int = this._rankTitleBg.y + this._rankTitleBg.height + UIConfig.TEXT_GAP;
         this._rankLabel = new MGlowLabel();
         this._rankLabel.adjustContent = false;
         this._rankLabel.setSize(40,_loc4_);
         this._rankLabel.setPosition(this._rankTitleBg.x,_loc5_);
         this._rankLabel.text = LangUtil.get("KILLDASHEWAN_RANK");
         addChild(this._rankLabel);
         this._nameLabel = new MGlowLabel();
         this._nameLabel.adjustContent = false;
         this._nameLabel.setSize(101,_loc4_);
         this._nameLabel.setPosition(this._rankLabel.x + this._rankLabel.width,_loc5_);
         this._nameLabel.text = LangUtil.get("KILLDASHEWAN_NAME");
         addChild(this._nameLabel);
         this._killCnt = new MGlowLabel();
         this._killCnt.adjustContent = false;
         this._killCnt.setSize(70,_loc4_);
         this._killCnt.setPosition(this._nameLabel.x + this._nameLabel.width,_loc5_);
         this._killCnt.text = LangUtil.get("KILLDASHEWAN_KILLCNT");
         addChild(this._killCnt);
         this._rankLabel.align = this._nameLabel.align = this._killCnt.align = "center";
         this.initList();
         _loc6_ = this._rankTitleBg.x + this._rankTitleBg.width + 20;
         var _loc7_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_ChunJieHuoDong_selfranktxt") as Class;
         this._selfInfoBg = new _loc7_() as Sprite;
         this._selfInfoBg.x = _loc6_;
         this._selfInfoBg.y = 0;
         addChild(this._selfInfoBg);
         this._selfRankLabel = new MGlowLabel();
         this._selfRankLabel.adjustContent = false;
         this._selfRankLabel.setSize(80,_loc4_);
         this._selfRankLabel.setPosition(this._selfInfoBg.x + this._selfInfoBg.width,this._selfInfoBg.y + 5);
         addChild(this._selfRankLabel);
         this._selfKillCntLabel = new MGlowLabel();
         this._selfKillCntLabel.adjustContent = false;
         this._selfKillCntLabel.setSize(80,_loc4_);
         this._selfKillCntLabel.setPosition(this._selfInfoBg.x + this._selfInfoBg.width,this._selfInfoBg.y + 40);
         addChild(this._selfKillCntLabel);
         this._selfKillCntLabel.color = this._selfRankLabel.color = UIConfig.UI_YELLOW;
         var _loc8_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_ChunJieHuoDong_qiansanbg") as Class;
         this._prizeBg = new _loc8_() as Sprite;
         this._prizeBg.x = this._selfInfoBg.x;
         this._prizeBg.y = this._selfInfoBg.y + this._selfInfoBg.height + 2;
         addChild(this._prizeBg);
         this._prizeLabel = new MGlowLabel();
         this._prizeLabel.adjustContent = false;
         this._prizeLabel.setSize(246,_loc4_);
         this._prizeLabel.setPosition(this._prizeBg.x,this._prizeBg.y - 3);
         this._prizeLabel.text = LangUtil.get("KILLDASHEWAN_PRIZE");
         this._prizeLabel.color = UIConfig.UI_YELLOW;
         this._prizeLabel.align = "center";
         addChild(this._prizeLabel);
         this._prize_1_Label = new MGlowLabel();
         this._prize_1_Label.adjustContent = false;
         this._prize_1_Label.setSize(240,_loc4_);
         this._prize_1_Label.setPosition(_loc6_ + 3,this._prizeLabel.y + this._prizeLabel.height);
         this._prize_1_Label.text = LangUtil.get("KILLDASHEWAN_PRIZE_1");
         this._prize_1_Label.color = UIConfig.UI_PINK;
         addChild(this._prize_1_Label);
         this._prize_2_Label = new MGlowLabel();
         this._prize_2_Label.adjustContent = false;
         this._prize_2_Label.setSize(240,_loc4_);
         this._prize_2_Label.setPosition(_loc6_ + 3,this._prize_1_Label.y + this._prize_1_Label.height + 4);
         this._prize_2_Label.text = LangUtil.get("KILLDASHEWAN_PRIZE_2");
         this._prize_2_Label.color = UIConfig.UI_BLUE;
         addChild(this._prize_2_Label);
         this._prize_3_Label = new MGlowLabel();
         this._prize_3_Label.adjustContent = false;
         this._prize_3_Label.setSize(240,_loc4_);
         this._prize_3_Label.setPosition(_loc6_ + 3,this._prize_2_Label.y + this._prize_2_Label.height + 4);
         this._prize_3_Label.text = LangUtil.get("KILLDASHEWAN_PRIZE_3");
         this._prize_3_Label.color = UIConfig.UI_GREEN;
         addChild(this._prize_3_Label);
         this._btn = new MButtonF();
         this._btn.width = UIConfig.btn_width_four;
         this._btn.x = this._prizeBg.x + this._prizeBg.width - this._btn.width;
         this._btn.y = this._prizeBg.height + this._prizeBg.y + 2;
         this._btn.text = LangUtil.get("KILLDASHEWAN_BTN_TXT");
         this._btn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         addChild(this._btn);
         this._huoDouRule = new TextArea2(UIConfig.UI_WHITE);
         this._huoDouRule.adjustContent = false;
         this._huoDouRule.hasGlow = true;
         this._huoDouRule.paddingH = 0;
         this._huoDouRule.leading = 4;
         this._huoDouRule.setSize(this._prizeBg.width,136);
         this._huoDouRule.setPosition(_loc6_,this._btn.y + this._btn.height);
         this._huoDouRule.htmlText = LangUtil.get("KILLDASHEWAN_RULE");
         addChild(this._huoDouRule);
         this.updateSelfInfo(this._rankList,this._selfKillCnt);
         this.updateRankList(this._rankList);
      }
      
      private function getSelfRank(param1:Array) : int
      {
         var _loc4_:KillDaSheWanInfo = null;
         var _loc2_:int = -1;
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_];
            if(_loc4_.chrId == API.dataCenter.stats.id)
            {
               _loc2_ = _loc3_ + 1;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function destroy() : void
      {
         var _loc1_:KillSheCell = null;
         this._btn.removeEventListener(MouseEvent.CLICK,this.lingQuHandler);
         for each(_loc1_ in this._killCells)
         {
            _loc1_.destroy();
         }
      }
   }
}

