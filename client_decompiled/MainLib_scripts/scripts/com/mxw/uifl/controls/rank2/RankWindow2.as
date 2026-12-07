package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IRankWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.juedou.JueDouManager;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.setTimeout;
   
   public class RankWindow2 extends UIWindow implements IRankWindow
   {
      
      private var rightBg:Sprite;
      
      private var tongJiBtn:MButton3;
      
      private var vLine:Sprite;
      
      private var rankMenuContainer:Sprite;
      
      private var currBangDan:RankMenuCell2;
      
      private var _ruleText:TextArea2;
      
      private var _pageComponent:PageComponent;
      
      private var myRankbg:Sprite;
      
      private var leftPanel:Sprite;
      
      private var rightPanel:Sprite;
      
      public var rankPet:RankPetPane2;
      
      private var bangDanBg:Sprite;
      
      private var rankMenuScrollPane:ScrollPane;
      
      private var rankManager:RankWindowManager = RankWindowManager.getInstance();
      
      public var rankEquip:RankEquipPane2;
      
      private var rankMenuCells:Array = [];
      
      public var rankList:RankListPane2;
      
      private var renJieBtn:MButton3;
      
      private var hLine:Sprite;
      
      private var myRank:MLabel;
      
      public function RankWindow2()
      {
         super(620,385,true);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         JueDouManager.getInstance().rankIndex = -1;
         this.destroy();
         super.onCloseBtnClick(param1);
      }
      
      private function queryMyRank(param1:Array) : void
      {
         var _loc2_:int = -1;
         var _loc3_:int = int(param1.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(param1[_loc4_].charId == API.dataCenter.stats.id)
            {
               _loc2_ = _loc4_ + 1;
            }
            _loc4_++;
         }
         var _loc5_:String = _loc2_ == -1 ? CN.RANK_MY_RANK_NOT_ENOUGH : _loc2_ + "";
         this.myRank.htmlText = CN.replaceString(CN.RANK_MY_RANK,_loc5_);
      }
      
      private function requestListData() : void
      {
         var _loc1_:int = int(this.currBangDan.data.rankMenuId);
         var _loc2_:Boolean = !this.renJieBtn.enabled;
         this.rankManager.requestPaiHangList(_loc1_,_loc2_);
      }
      
      override protected function createChildren() : void
      {
         title = CN.RANK_WINDOW;
         _contentBg.width = 608;
         _contentBg.height = 340;
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_RankWindow_Bg1",true);
         if(_loc1_.content)
         {
            this.onComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onComplete);
         }
      }
      
      private function setTitle() : void
      {
         if(this.currBangDan.data.rankMenuId != 2)
         {
            this.rankEquip.setTitle(this.currBangDan.data.rankMenuId);
         }
         else
         {
            this.rankPet.setTitle(this.currBangDan.data.rankMenuId);
         }
      }
      
      private function __onTongJiBtnClick(param1:MouseEvent) : void
      {
         this.changeTab(1);
         this.removeTitle();
      }
      
      public function setDefaultRequest() : void
      {
      }
      
      public function setCharData(param1:Object) : void
      {
      }
      
      private function initUI() : void
      {
         this.rankManager.getRankEtcData();
         this.createLeftPanelView();
         this.createRightPanelView();
         this.createRankMenu();
      }
      
      private function createRightPanelView() : void
      {
         this.rightPanel = new Sprite();
         this.rightPanel.x = this.leftPanel.x + this.leftPanel.width;
         this.rightPanel.y = this.leftPanel.y;
         addChild(this.rightPanel);
         this.rightPanel.mouseEnabled = false;
         this.renJieBtn = new MTabButtonF();
         this.renJieBtn.text = CN.RANK_LIST_RENJIE_BANG;
         this.renJieBtn.width = UIConfig.btn_width_three;
         this.renJieBtn.x = 5;
         this.renJieBtn.y = 5;
         this.renJieBtn.addEventListener(MouseEvent.CLICK,this.__onRenJieBtnClick,false,0,true);
         this.renJieBtn.selected = this.renJieBtn.visible = this.renJieBtn.enabled = true;
         this.rightPanel.addChild(this.renJieBtn);
         this.tongJiBtn = new MTabButtonF();
         this.tongJiBtn.text = CN.RANK_LIST_TONGJIE_BANG;
         this.tongJiBtn.width = UIConfig.btn_width_three;
         this.tongJiBtn.x = this.renJieBtn.x + this.renJieBtn.width;
         this.tongJiBtn.y = this.renJieBtn.y;
         this.tongJiBtn.addEventListener(MouseEvent.CLICK,this.__onTongJiBtnClick,false,0,true);
         this.tongJiBtn.selected = this.tongJiBtn.visible = this.tongJiBtn.enabled = false;
         this.rightPanel.addChild(this.tongJiBtn);
         this.rightBg = new MPane_background();
         this.rightBg.width = 477;
         this.rightBg.height = 281;
         this.rightBg.y = 25;
         this.rightPanel.addChild(this.rightBg);
         var _loc1_:MLabel = BaseUtil.getLabel(CN.RANK_WINDOW_TIP,UIConfig.UI_GREEN,true);
         _loc1_.adjustContent = false;
         _loc1_.x = 240;
         _loc1_.y = this.renJieBtn.y;
         _loc1_.width = 232;
         _loc1_.height = 16;
         _loc1_.align = TextFormatAlign.CENTER;
         this.rightPanel.addChild(_loc1_);
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_RankWindow_RankListBg") as Class;
         if(_loc2_)
         {
            this.myRankbg = new _loc2_() as Sprite;
            this.myRankbg.width = 230;
            this.myRankbg.height = 25;
            this.myRankbg.y = 280;
            this.rightPanel.addChild(this.myRankbg);
         }
         this.myRank = this.cretateLabel(230,0,this.myRankbg.y + 2,this.rightPanel);
         this.myRank.text = "--";
         this.myRank.setPosition(0,this.myRankbg.y + 2);
         if(!this._pageComponent)
         {
            this._pageComponent = new PageComponent(50,10);
            this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
            this._pageComponent.x = 230 / 2 - this._pageComponent.width / 2;
            this._pageComponent.y = this.myRankbg.y + 30;
            this.rightPanel.addChild(this._pageComponent);
         }
         this.createRightListPanel();
         this.createRightShowPanel();
      }
      
      public function setPetData(param1:Object) : void
      {
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         this.rankList.requestData(this._pageComponent.indexBegin,this._pageComponent.indexEnd,this._pageComponent.currentPage);
      }
      
      private function selecteRankMenu(param1:RankMenuCell2) : void
      {
         if(this.currBangDan)
         {
            this.currBangDan.selected = false;
         }
         this.currBangDan = param1;
         this.currBangDan.selected = true;
         this.renJieBtn.selected = true;
         if(this.currBangDan.data.descs.length > 1)
         {
            this.tongJiBtn.visible = true;
         }
         else
         {
            this.tongJiBtn.visible = false;
         }
         this._ruleText.text = this.currBangDan.data.descs[0];
         var _loc2_:String = this.currBangDan.data.showType == 0 ? CN.RANK_LIST_NAME : CN.RANK_LIST_PET_OWNER;
         var _loc3_:String = this.currBangDan.data.valueName;
         var _loc4_:Boolean = this.currBangDan.data.showType == 0 ? true : false;
         this.rankList.setListTitle(_loc2_,_loc3_,_loc4_);
         this.showPetOrEquip(_loc4_);
         this.__onRenJieBtnClick(null);
      }
      
      private function __onRenJieBtnClick(param1:MouseEvent) : void
      {
         this.changeTab(0);
         this.setTitle();
      }
      
      private function __selectRank(param1:MouseEvent) : void
      {
         this.rankManager.clickRankList = false;
         this.selecteRankMenu(param1.currentTarget as RankMenuCell2);
      }
      
      private function onComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onComplete);
         }
         this.initUI();
      }
      
      private function removeTitle() : void
      {
         this.rankEquip.removeTitle();
         this.rankPet.removeTitle();
      }
      
      private function setBgWidth(param1:Boolean) : void
      {
         if(param1)
         {
            this.rightBg.height = 281;
         }
         else
         {
            this.rightBg.height = 312;
         }
      }
      
      private function changeTab(param1:int) : void
      {
         this.rankManager.clickRankList = false;
         this.tongJiBtn.selected = this.renJieBtn.enabled = param1 != 0;
         this.renJieBtn.selected = this.tongJiBtn.enabled = param1 != 1;
         this._ruleText.text = this.currBangDan.data.descs[param1];
         this.requestListData();
      }
      
      private function createRankMenu() : void
      {
         var _loc1_:RankMenuCell2 = null;
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         while(this.rankMenuContainer.numChildren > 0)
         {
            this.rankMenuContainer.removeChildAt(0);
         }
         for each(_loc3_ in this.rankManager.rankData)
         {
            _loc1_ = new RankMenuCell2();
            _loc1_.titleLable = _loc3_.name;
            _loc1_.setData(_loc3_);
            _loc1_.y = _loc2_;
            _loc1_.addEventListener(MouseEvent.CLICK,this.__selectRank,false,0,true);
            _loc2_ += _loc1_.height;
            this.rankMenuContainer.addChild(_loc1_);
            this.rankMenuCells.push(_loc1_);
         }
         this.rankMenuScrollPane.source = this.rankMenuContainer;
         this.rankMenuScrollPane.update();
         if(JueDouManager.getInstance().rankIndex > 0)
         {
            _loc4_ = JueDouManager.getInstance().rankIndex;
            setTimeout(this.scrollPaneBarPos,500);
            this.selecteRankMenu(this.rankMenuCells[_loc4_]);
         }
         else
         {
            this.selecteRankMenu(this.rankMenuCells[0]);
         }
      }
      
      private function showPetOrEquip(param1:Boolean) : void
      {
         this.rankPet.visible = !param1;
         this.rankEquip.visible = param1;
         this.hLine.visible = param1;
         this.setBgWidth(param1);
      }
      
      public function removeOrSetTitle() : void
      {
         if(this.tongJiBtn.selected)
         {
            this.removeTitle();
         }
         else if(this._pageComponent.currentPage >= 2)
         {
            this.removeTitle();
         }
         else
         {
            this.setTitle();
         }
      }
      
      public function setData(param1:int, param2:Boolean, param3:Array) : void
      {
         this._pageComponent.reset(param3.length,10);
         this.queryMyRank(param3);
         this.rankList.listData = param3;
         this.rankList.renJieBang = param2;
         if(param3.length > 0)
         {
            this.rankList.selectDefaultItem();
         }
      }
      
      public function destroy() : void
      {
         var _loc1_:RankMenuCell2 = null;
         for each(_loc1_ in this.rankMenuCells)
         {
            _loc1_.removeEventListener(MouseEvent.CLICK,this.__selectRank);
            _loc1_.destroy();
         }
      }
      
      private function createRightShowPanel() : void
      {
         this.rankPet = new RankPetPane2();
         this.rankPet.x = this.vLine.x + 5;
         this.rankPet.y = this.vLine.y + 2;
         this.rankPet.mouseEnabled = false;
         this.rightPanel.addChild(this.rankPet);
         this.rankEquip = new RankEquipPane2();
         this.rankEquip.x = this.vLine.x + 5;
         this.rankEquip.y = this.vLine.y + 2;
         this.rankEquip.mouseEnabled = false;
         this.rightPanel.addChild(this.rankEquip);
         this.rankPet.visible = this.rankEquip.visible = false;
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_RankWindow_Line") as Class;
         this.hLine = new _loc1_() as Sprite;
         this.hLine.x = this.rankEquip.x;
         this.hLine.y = this.rankEquip.y + 252;
         this.hLine.width -= 20;
         this.rightPanel.addChild(this.hLine);
      }
      
      private function createRightListPanel() : void
      {
         this.rankList = new RankListPane2();
         this.rankList.y = this.renJieBtn.y + this.renJieBtn.height;
         this.rankList.x = 3;
         this.rightPanel.addChild(this.rankList);
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_RankWindow_VLine") as Class;
         this.vLine = new _loc1_() as Sprite;
         this.vLine.y = this.rankList.y;
         this.vLine.x = this.rankList.x + this.rankList.width;
         this.vLine.height += 2;
         this.rightPanel.addChild(this.vLine);
      }
      
      private function cretateLabel(param1:Number, param2:Number, param3:Number, param4:Sprite, param5:uint = 16777215) : MLabel
      {
         var _loc6_:MLabel = new MGlowLabel();
         _loc6_.adjustContent = false;
         _loc6_.showTip = false;
         var _loc7_:TextFormat = new TextFormat();
         _loc7_.size = 12;
         _loc7_.align = "center";
         _loc7_.color = param5;
         _loc6_.textFormat = _loc7_;
         _loc6_.setSize(param1,20);
         _loc6_.setPosition(param2,param3);
         _loc6_.doubleClickEnabled = false;
         param4.addChild(_loc6_);
         return _loc6_;
      }
      
      private function createLeftPanelView() : void
      {
         this.leftPanel = new Sprite();
         this.leftPanel.x = _contentBg.x;
         this.leftPanel.y = _contentBg.y;
         addChild(this.leftPanel);
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_RankWindow_Bg1") as Class;
         this.bangDanBg = new _loc1_() as Sprite;
         this.bangDanBg.x = 5;
         this.bangDanBg.y = 10;
         this.leftPanel.addChild(this.bangDanBg);
         var _loc2_:DisplayObject = BaseUtil.getLabel2(LangUtilUI.get("UI_5"),30);
         _loc2_.x = 50;
         _loc2_.y = 10;
         this.leftPanel.addChild(_loc2_);
         this.rankMenuContainer = new Sprite();
         this.rankMenuScrollPane = new ScrollPane();
         this.rankMenuScrollPane.width = 105;
         this.rankMenuScrollPane.height = 123;
         this.rankMenuScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.rankMenuScrollPane.x = 5;
         this.rankMenuScrollPane.y = 25;
         this.bangDanBg.addChild(this.rankMenuScrollPane);
         var _loc3_:Sprite = new _loc1_() as Sprite;
         _loc3_.x = 5;
         _loc3_.y = this.bangDanBg.y + this.bangDanBg.height + 8;
         this.leftPanel.addChild(_loc3_);
         var _loc4_:DisplayObject = BaseUtil.getLabel2(LangUtilUI.get("UI_41"),56);
         _loc4_.x = 39;
         _loc4_.y = _loc3_.y;
         this.leftPanel.addChild(_loc4_);
         this._ruleText = new TextArea2();
         this._ruleText.paddingH = this._ruleText.paddingV = 0;
         this._ruleText.setSize(106,125);
         this._ruleText.setPosition(15,_loc3_.y + 25);
         this._ruleText.text = "";
         this._ruleText.hasGlow = true;
         this.leftPanel.addChild(this._ruleText);
      }
      
      private function scrollPaneBarPos() : void
      {
         try
         {
            this.rankMenuScrollPane.verticalScrollPosition = this.rankMenuScrollPane.maxVerticalScrollPosition;
         }
         catch(e:Error)
         {
         }
      }
   }
}

