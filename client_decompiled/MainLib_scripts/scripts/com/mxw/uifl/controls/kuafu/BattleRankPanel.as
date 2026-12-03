package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.data.war.WarChampionInfo;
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
   
   public class BattleRankPanel extends Sprite
   {
      
      private var _charactorContainer:Sprite;
      
      private var _charBackground:DisplayObject;
      
      private var _shopBtn:MButton3;
      
      private var _lingQuBtn:MButton3;
      
      private var _paiMingLabel:MLabel;
      
      private var _selectedItem:WarChampionInfo;
      
      private var _data:Array;
      
      private var _bottomLabel:MLabel;
      
      private var _packageBtn:MButton3;
      
      private var _helpBtn:MButton3;
      
      private var _infoField:TextArea2;
      
      private var _promptLabel:MLabel;
      
      private var myImgChar:CharacterSprite;
      
      private var _kuaFuBtn:MButton3;
      
      private var _descField:TextArea2;
      
      private var _pageControler:PageComponent;
      
      private var _list:List;
      
      public function BattleRankPanel()
      {
         super();
         this.createChildren();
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
      
      private function lingQuShouYiHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().showKuaFuPackageWindow();
      }
      
      private function createChildren() : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:Point = null;
         var _loc6_:DisplayObject = null;
         this._promptLabel = BaseUtil.getLabel(CN.replaceString(LangUtil.get("KUAFUACTIVITY_DESC_3"),KuaFuManager.KUA_FU_LEVEL),UIConfig.UI_ORANGE);
         this._promptLabel.width = 355;
         this._promptLabel.align = "center";
         this._promptLabel.adjustContent = false;
         this._promptLabel.setPosition(UIConfig.BORDER_GAP + 280,0);
         addChild(this._promptLabel);
         this._charactorContainer = new Sprite();
         this._charactorContainer.x = UIConfig.BORDER_GAP;
         this._charactorContainer.y = 20;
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
         _loc2_ = new MPane_background();
         _loc2_.x = 158;
         _loc2_.y = this._charactorContainer.y;
         _loc2_.width = 478;
         _loc2_.height = 240;
         addChild(_loc2_);
         this._list.x = _loc2_.x + UIConfig.BORDER_GAP;
         this._list.y = _loc2_.y + 24;
         this._list.width = _loc2_.width - UIConfig.BORDER_GAP * 2;
         this._list.height = 212;
         this._list.rowHeight = 21;
         this._list.setStyle("cellRenderer",KuaFuActivityCell);
         addChild(this._list);
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.selectedItemHandler);
         _loc3_ = new Point();
         _loc3_.x = _loc2_.x;
         _loc3_.y = _loc2_.y + 2;
         var _loc4_:Number = 60;
         var _loc5_:Array = LangUtil.get("KUAFUACTIVITY_LIST_NAMES").split(",");
         this.createListLable(_loc5_[0],_loc3_,_loc4_);
         _loc3_.x += _loc4_;
         _loc4_ = 120;
         this.createListLable(_loc5_[1],_loc3_,_loc4_);
         _loc3_.x += _loc4_;
         _loc4_ = 100;
         this.createListLable(_loc5_[2],_loc3_,_loc4_);
         _loc3_.x += _loc4_;
         _loc4_ = 60;
         this.createListLable(_loc5_[3],_loc3_,_loc4_);
         _loc3_.x += _loc4_;
         _loc4_ = 60;
         this.createListLable(_loc5_[4],_loc3_,_loc4_);
         _loc3_.x += _loc4_;
         _loc4_ = 60;
         this.createListLable(_loc5_[5],_loc3_,_loc4_,false);
         _loc6_ = new LineHPicF();
         _loc6_.width = this._list.width;
         _loc6_.x = this._list.x;
         _loc6_.y = _loc3_.y + 20;
         addChild(_loc6_);
         var _loc7_:DisplayObject = new MPane_background();
         _loc7_.x = this._charactorContainer.x;
         _loc7_.y = this._charactorContainer.y + 219;
         _loc7_.width = 150;
         _loc7_.height = 75;
         addChild(_loc7_);
         this._infoField = new TextArea2();
         this._infoField.leading = 4;
         this._infoField.hasGlow = true;
         this._infoField.setSize(_loc7_.width,_loc7_.height);
         this._infoField.setPosition(_loc7_.x + 2,_loc7_.y);
         addChild(this._infoField);
         this._bottomLabel = BaseUtil.getLabel(LangUtil.get("KUAFUACTIVITY_QINGKONG_PROMPT"),UIConfig.UI_GREEN);
         this._bottomLabel.adjustContent = false;
         this._bottomLabel.width = _loc7_.width;
         this._bottomLabel.setPosition(this._charactorContainer.x,_loc7_.y + _loc7_.height + 4);
         addChild(this._bottomLabel);
         this._pageControler = new PageComponent(0);
         this._pageControler.x = _loc2_.x + (_loc2_.width - this._pageControler.width) / 2;
         this._pageControler.y = _loc2_.y + _loc2_.height;
         addChild(this._pageControler);
         this._pageControler.addEventListener(PageEvent.SET_PAGE,this.pageChangedHandler);
         this._descField = new TextArea2(UIConfig.UI_GREEN);
         this._descField.hasGlow = true;
         this._descField.setSize(_loc2_.width,40);
         this._descField.setPosition(_loc2_.x,this._pageControler.y + 18);
         this._descField.leading = 4;
         this._descField.text = LangUtil.get("KUAFUACTIVITY_DESC_1");
         addChild(this._descField);
         this._paiMingLabel = BaseUtil.getLabel("");
         this._paiMingLabel.adjustContent = false;
         this._paiMingLabel.width = 386;
         this._paiMingLabel.setPosition(this._descField.x,this._descField.y + this._descField.height + 4);
         addChild(this._paiMingLabel);
         this._lingQuBtn = BaseUtil.getButton(LangUtil.get("KUAFUACTIVITY_LINGQU_BUTTON_NAME"));
         this._lingQuBtn.isScale9Grid = false;
         this._lingQuBtn.isDelay = false;
         this._lingQuBtn.width = 82;
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuJiangLiHandler);
         this._lingQuBtn.x = 548;
         this._lingQuBtn.y = this._paiMingLabel.y + 2;
         this._lingQuBtn.enabled = false;
         addChild(this._lingQuBtn);
         this._infoField.text = CN.replaceString(LangUtil.get("KUAFUACTIVITY_CHARACTOR_DESC"),"","","","");
         this._helpBtn = BaseUtil.getButton(LangUtil.get("KUAFUACTIVITY_HELP_BUTTON_NAME"));
         this._helpBtn.isScale9Grid = false;
         this._helpBtn.width = 118;
         this._helpBtn.addEventListener(MouseEvent.CLICK,this.helpHandler);
         addChild(this._helpBtn);
         this._kuaFuBtn = BaseUtil.getButton(LangUtil.get("KUAFUACTIVITY_CHUANRUZHANCHANG_BUTTON_NAME"));
         this._kuaFuBtn.isScale9Grid = false;
         this._kuaFuBtn.width = 95;
         this._kuaFuBtn.addEventListener(MouseEvent.CLICK,this.enterBattleHandler);
         addChild(this._kuaFuBtn);
         this._packageBtn = BaseUtil.getButton(LangUtil.get("KUAFUACTIVITY_SHOUYIQUHUI_BUTTON_NAME"));
         this._packageBtn.isScale9Grid = false;
         this._packageBtn.width = 118;
         this._packageBtn.addEventListener(MouseEvent.CLICK,this.lingQuShouYiHandler);
         addChild(this._packageBtn);
         this._shopBtn = BaseUtil.getButton(LangUtil.get("KUAFUACTIVITY_SHENGWANG_BUTTON_NAME"));
         this._shopBtn.isScale9Grid = false;
         this._shopBtn.width = 82;
         this._shopBtn.addEventListener(MouseEvent.CLICK,this.openShopHandler);
         this._shopBtn.enabled = false;
         addChild(this._shopBtn);
      }
      
      private function helpHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.KUA_FU_HELP_WINDOW);
      }
      
      private function enterBattleHandler(param1:MouseEvent) : void
      {
         API.characterHandler.MovePlayerToNpc(12);
      }
      
      public function updateLayout(param1:Number) : void
      {
         this._shopBtn.y = this._packageBtn.y = this._kuaFuBtn.y = this._helpBtn.y = this._lingQuBtn.y + this._lingQuBtn.height + 8;
         this._helpBtn.x = (param1 - this._helpBtn.width - this._shopBtn.width - this._kuaFuBtn.width - this._packageBtn.width - 30) / 2;
         this._kuaFuBtn.x = this._helpBtn.x + this._helpBtn.width + 10;
         this._packageBtn.x = this._kuaFuBtn.x + this._kuaFuBtn.width + 10;
         this._shopBtn.x = this._packageBtn.x + this._packageBtn.width + 10;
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
      
      private function openShopHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.KUA_FU_CASHSHOP_WINDOW);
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
      
      private function pageChangedHandler(param1:PageEvent) : void
      {
         this.updateList();
      }
      
      public function destroy() : void
      {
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
      
      public function setCharData(param1:CharacterFullInfo) : void
      {
         if(Boolean(this._selectedItem) && param1.cid == this._selectedItem.character_id)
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
            this._infoField.text = CN.replaceString(LangUtil.get("KUAFUACTIVITY_CHARACTOR_DESC"),this._selectedItem.world_id,this._selectedItem.name,this._selectedItem.level,this._selectedItem.win_prob);
         }
      }
      
      private function selectedItemHandler(param1:ListEvent) : void
      {
         var _loc2_:WarChampionInfo = param1.item as WarChampionInfo;
         if(!this._selectedItem || this._selectedItem != _loc2_)
         {
            API.client.requestWarPanel_championInfo(_loc2_.war_channel_id);
            this._selectedItem = _loc2_;
         }
      }
      
      private function lingQuJiangLiHandler(param1:MouseEvent) : void
      {
         API.client.requestWarPanel_action_gainChampionAward();
      }
      
      public function setData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:WarChampionInfo = null;
         if(param1)
         {
            this._data = param1;
            this._data.sortOn("war_channel_id",Array.NUMERIC);
            this._pageControler.reset(this._data.length,10);
            if(this._pageControler.currentPage == -1)
            {
               this._pageControler.currentPage = 1;
            }
            if(param1.length == 0)
            {
               this._pageControler.currentPage = 0;
            }
            this.updateList();
            _loc2_ = int(param1.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = param1[_loc3_];
               if(_loc4_.character_id == API.dataCenter.stats.id)
               {
                  this._lingQuBtn.enabled = true;
                  this._paiMingLabel.htmlText = CN.replaceString(LangUtil.get("KUAFUACTIVITY_DESC_2"),LangUtil.get("COMMON_SHANGBANG"),2);
                  return;
               }
               _loc3_++;
            }
         }
         this._paiMingLabel.htmlText = CN.replaceString(LangUtil.get("KUAFUACTIVITY_DESC_2"),LangUtil.get("RANK_MY_RANK_NOT_ENOUGH"),0);
         this._lingQuBtn.enabled = false;
      }
   }
}

