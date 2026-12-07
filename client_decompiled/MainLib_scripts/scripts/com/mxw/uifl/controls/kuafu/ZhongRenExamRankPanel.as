package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.war.WarWorldcupResultInfo;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.enums.Action;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import fl.controls.List;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class ZhongRenExamRankPanel extends Sprite
   {
      
      private var _resultBtn:MButton3;
      
      private var _charactorContainer:Sprite;
      
      private var _charBackground:DisplayObject;
      
      private var _paiMingLabel:MLabel;
      
      private var _ruleBtn:MButton3;
      
      private var _lingQuBtn:MButton3;
      
      private var _data:Array;
      
      private var _joinBtn:MButton3;
      
      private var _packageBtn:MButton3;
      
      private var myImgChar:CharacterSprite;
      
      private var _descField:TextArea2;
      
      private var _infoField:TextArea2;
      
      private var _timeRuleBtn:MButton3;
      
      private var _pageControler:PageComponent;
      
      private var _list:List;
      
      private var _selectedItem:WarWorldcupResultInfo;
      
      public function ZhongRenExamRankPanel()
      {
         super();
         this.createChildren();
      }
      
      private function lingQuShouYiHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().showKuaFuPackageWindow();
      }
      
      public function onWarWorldCup_updateCupResults(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:WarWorldcupResultInfo = null;
         if(param1)
         {
            this._data = [].concat(param1);
            this._data = this._data.filter(this.fiterCupResults);
            this._data.sortOn("xiaoZu",Array.NUMERIC);
            this._pageControler.reset(this._data.length,10);
            if(this._pageControler.currentPage == -1)
            {
               this._pageControler.currentPage = 1;
            }
            if(this._data.length == 0)
            {
               this._pageControler.currentPage = 0;
            }
            this.updateList();
            _loc2_ = int(this._data.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = this._data[_loc3_];
               if(_loc4_.charId == API.dataCenter.stats.id)
               {
                  this._paiMingLabel.htmlText = CN.replaceString(LangUtil.get("ZHONGREN_RANK_SHANGBANG_DESC"),LangUtil.get("COMMON_SHANGBANG"));
                  return;
               }
               _loc3_++;
            }
         }
         this._paiMingLabel.htmlText = CN.replaceString(LangUtil.get("ZHONGREN_RANK_SHANGBANG_DESC"),LangUtil.get("RANK_MY_RANK_NOT_ENOUGH"));
      }
      
      private function updateList() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(Boolean(this._data) && this._pageControler.currentPage > 0)
         {
            _loc1_ = this._pageControler.pageItems * (this._pageControler.currentPage - 1);
            _loc2_ = _loc1_ + this._pageControler.pageItems;
            if(_loc2_ > this._data.length)
            {
               _loc2_ = int(this._data.length);
            }
            this._list.dataProvider = new DataProvider(this._data.slice(_loc1_,_loc2_));
         }
         else
         {
            this._list.dataProvider = new DataProvider();
         }
      }
      
      private function joinHandler(param1:MouseEvent) : void
      {
         API.client.requestWarWorldcup_registerPlayer();
      }
      
      private function drawCharImage(param1:int) : void
      {
         this.myImgChar = API.characterHandler.getCharAliveLookJustFace(param1) as CharacterSprite;
         this.myImgChar.setAction(Action.stand);
         this.myImgChar.render();
         this.myImgChar.play();
         this.myImgChar.x = 73;
         this.myImgChar.y = 170;
         this._charactorContainer.addChild(this.myImgChar);
         API.customHander.addTick(this.myImgChar);
      }
      
      private function createChildren() : void
      {
         var _loc6_:DisplayObject = null;
         var _loc7_:DisplayObject = null;
         this._charactorContainer = new Sprite();
         this._charactorContainer.x = UIConfig.BORDER_GAP;
         addChild(this._charactorContainer);
         var _loc1_:DisplayObject = new RankWindowChar_background();
         _loc1_.width = 150;
         _loc1_.height = 212;
         this._charactorContainer.addChild(_loc1_);
         this._charBackground = new UISwfMovieClipAgent("UISwf_Char_EquipFront_background",true).mcIgnoreLoading;
         this._charBackground.x = 2;
         this._charBackground.y = 2;
         this._charactorContainer.addChild(this._charBackground);
         this._list = new List();
         var _loc2_:DisplayObject = new MPane_background();
         _loc2_.x = 160;
         _loc2_.y = this._charactorContainer.y;
         _loc2_.width = 478;
         _loc2_.height = 178;
         addChild(_loc2_);
         this._list.x = _loc2_.x + UIConfig.BORDER_GAP;
         this._list.y = _loc2_.y + 24;
         this._list.width = _loc2_.width - UIConfig.BORDER_GAP * 2;
         this._list.height = 150;
         this._list.rowHeight = 21;
         this._list.setStyle("cellRenderer",ZhongRenRankCell);
         addChild(this._list);
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.selectedItemHandler);
         var _loc3_:Point = new Point();
         _loc3_.x = _loc2_.x;
         _loc3_.y = _loc2_.y + 2;
         var _loc4_:Number = 60;
         var _loc5_:Array = LangUtil.get("ZHONGREN_RANK_LISR_NAMES").split("#");
         this.createListLable(_loc5_[0],_loc3_,_loc4_);
         _loc3_.x += _loc4_;
         _loc4_ = 190;
         this.createListLable(_loc5_[1],_loc3_,_loc4_);
         _loc3_.x += _loc4_;
         _loc4_ = 130;
         this.createListLable(_loc5_[2],_loc3_,_loc4_);
         _loc3_.x += _loc4_;
         _loc4_ = 100;
         this.createListLable(_loc5_[3],_loc3_,_loc4_,false);
         _loc6_ = new LineHPicF();
         _loc6_.width = this._list.width;
         _loc6_.x = this._list.x;
         _loc6_.y = _loc3_.y + 20;
         addChild(_loc6_);
         _loc7_ = new MPane_background();
         _loc7_.x = this._charactorContainer.x;
         _loc7_.y = this._charactorContainer.y + 219;
         _loc7_.width = 150;
         _loc7_.height = 104;
         addChild(_loc7_);
         this._infoField = new TextArea2();
         this._infoField.leading = 4;
         this._infoField.hasGlow = true;
         this._infoField.setSize(_loc7_.width,_loc7_.height);
         this._infoField.setPosition(_loc7_.x + 2,_loc7_.y);
         addChild(this._infoField);
         this._pageControler = new PageComponent(0,7);
         this._pageControler.x = _loc2_.x + (_loc2_.width - this._pageControler.width) / 2;
         this._pageControler.y = _loc2_.y + _loc2_.height;
         addChild(this._pageControler);
         this._pageControler.addEventListener(PageEvent.SET_PAGE,this.pageChangedHandler);
         this._descField = new TextArea2(UIConfig.UI_GREEN);
         this._descField.hasGlow = true;
         this._descField.setSize(_loc2_.width,108);
         this._descField.setPosition(_loc2_.x,this._pageControler.y + 18);
         this._descField.leading = 4;
         this._descField.htmlText = LangUtil.get("ZHONGREN_RANK_DESC");
         addChild(this._descField);
         this._paiMingLabel = BaseUtil.getLabel("");
         this._paiMingLabel.adjustContent = false;
         this._paiMingLabel.width = 386;
         this._paiMingLabel.htmlText = CN.replaceString(LangUtil.get("ZHONGREN_RANK_SHANGBANG_DESC"),LangUtil.get("RANK_MY_RANK_NOT_ENOUGH"),0);
         this._paiMingLabel.setPosition(this._descField.x,this._descField.y + this._descField.height);
         addChild(this._paiMingLabel);
         this._lingQuBtn = BaseUtil.getButton(LangUtil.get("KUAFUACTIVITY_LINGQU_BUTTON_NAME"));
         this._lingQuBtn.isScale9Grid = false;
         this._lingQuBtn.isDelay = false;
         this._lingQuBtn.width = 82;
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuJiangLiHandler);
         this._lingQuBtn.x = 548;
         this._lingQuBtn.y = this._paiMingLabel.y;
         addChild(this._lingQuBtn);
         this._infoField.htmlText = CN.replaceString(LangUtil.get("ZHONGREN_RANK_INFO"),"","","");
         this._ruleBtn = BaseUtil.getButton(LangUtil.get("ZHONGREN_RULE_BUTTON_NAME"));
         this._ruleBtn.isScale9Grid = false;
         this._ruleBtn.width = UIConfig.btn_width_six;
         this._ruleBtn.addEventListener(MouseEvent.CLICK,this.showRuleWindowHandler);
         addChild(this._ruleBtn);
         this._timeRuleBtn = BaseUtil.getButton(LangUtil.get("ZHONGREN_TIME_RULE_BUTTON_NAME"));
         this._timeRuleBtn.isScale9Grid = false;
         this._timeRuleBtn.width = 136;
         this._timeRuleBtn.addEventListener(MouseEvent.CLICK,this.showTimeRuleWindowHandler);
         addChild(this._timeRuleBtn);
         this._resultBtn = BaseUtil.getButton(LangUtil.get("ZHONGREN_RESULT_BUTTON_NAME"));
         this._resultBtn.isScale9Grid = false;
         this._resultBtn.width = UIConfig.btn_width_five;
         this._resultBtn.addEventListener(MouseEvent.CLICK,this.showResultWindowHandler);
         addChild(this._resultBtn);
         this._packageBtn = BaseUtil.getButton(LangUtil.get("ZHONGREN_BAOGUO_BUTTON_NAME"));
         this._packageBtn.isScale9Grid = false;
         this._packageBtn.width = UIConfig.btn_width_four;
         this._packageBtn.addEventListener(MouseEvent.CLICK,this.lingQuShouYiHandler);
         addChild(this._packageBtn);
         this._joinBtn = BaseUtil.getButton(LangUtil.get("ZHONGREN_JOIN_BUTTON_NAME"));
         this._joinBtn.isScale9Grid = false;
         this._joinBtn.width = UIConfig.btn_width_six;
         this._joinBtn.addEventListener(MouseEvent.CLICK,this.joinHandler);
         addChild(this._joinBtn);
      }
      
      public function destroy() : void
      {
         API.ui.content.setDOShow(UIConfig.ZHONGREN_ZHU_WEI_WINDOW,false);
         if(this.myImgChar)
         {
            API.customHander.removeTick(this.myImgChar);
            if(this.myImgChar.parent)
            {
               this._charactorContainer.removeChild(this.myImgChar);
            }
         }
         this.myImgChar = null;
      }
      
      private function showResultWindowHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.ZHONGREN_RESULT_WINDOW);
         API.client.requestWarWorldcup_queryMatchResult();
      }
      
      private function showRuleWindowHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.ZHONGREN_RULE_WINDOW);
      }
      
      public function updateLayout(param1:Number) : void
      {
         this._resultBtn.y = this._joinBtn.y = this._packageBtn.y = this._timeRuleBtn.y = this._ruleBtn.y = this._lingQuBtn.y + this._lingQuBtn.height + 8;
         this._timeRuleBtn.x = this._ruleBtn.x + this._ruleBtn.width + 10;
         this._joinBtn.x = param1 - this._joinBtn.width;
         this._packageBtn.x = this._joinBtn.x - this._packageBtn.width - 10;
         this._resultBtn.x = this._packageBtn.x - this._resultBtn.width - 10;
      }
      
      private function showTimeRuleWindowHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.ZHONGREN_TIME_RULE_WINDOW);
      }
      
      private function pageChangedHandler(param1:PageEvent) : void
      {
         this.updateList();
      }
      
      public function setCharData(param1:CharacterFullInfo) : void
      {
         if(Boolean(this._selectedItem) && param1.cid == this._selectedItem.charId)
         {
            if(this.myImgChar)
            {
               API.customHander.removeTick(this.myImgChar);
               if(this.myImgChar.parent)
               {
                  this._charactorContainer.removeChild(this.myImgChar);
               }
            }
            this.drawCharImage(param1.face);
            this._infoField.htmlText = CN.replaceString(LangUtil.get("ZHONGREN_RANK_INFO"),"-",this._selectedItem.name,param1.level);
         }
      }
      
      private function selectedItemHandler(param1:ListEvent) : void
      {
         var _loc2_:WarWorldcupResultInfo = param1.item as WarWorldcupResultInfo;
         if(!this._selectedItem || this._selectedItem != _loc2_)
         {
            API.client.requestWarWorldcup_getWinnerInfo(_loc2_.charId);
            this._selectedItem = _loc2_;
            API.ui.content.setDOShow(UIConfig.ZHONGREN_ZHU_WEI_WINDOW,false);
         }
      }
      
      private function lingQuJiangLiHandler(param1:MouseEvent) : void
      {
         API.client.requestWarWorldcup_getPrize();
      }
      
      private function fiterCupResults(param1:WarWorldcupResultInfo, param2:int, param3:Array) : Boolean
      {
         return param1.charId != -1;
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_ZHONG_SE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y);
         _loc5_.setSize(param3,20);
         _loc5_.text = param1;
         addChild(_loc5_);
         if(param4)
         {
            _loc6_ = new TableSeparatorLineF();
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y;
            addChild(_loc6_);
         }
      }
   }
}

