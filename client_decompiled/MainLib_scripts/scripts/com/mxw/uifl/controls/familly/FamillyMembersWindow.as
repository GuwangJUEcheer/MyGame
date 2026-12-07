package com.mxw.uifl.controls.familly
{
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class FamillyMembersWindow extends UIWindow
   {
      
      private static const LABEL_STRINGS:Array = [CN.FAMILLY_MEMBERS_NAME,CN.CHARACTOR_LEVEL,CN.FAMILLY_MEMBERS_ZHIWU,CN.FAMILLY_MEMBERS_SKILL_CENGSHU,CN.BA_MEN_JINDU,CN.CHENG_JIU_JINDU,CN.FAMILLY_MEMBERS_ZHANCHANG_SHENGWANG,CN.FAMILLY_MEMBERS_BENZHOU_BOSS,CN.FAMILLY_GONGXIAN_WINDOW_GONGXIAN];
      
      private static const SORT_FIELDS:Array = ["name","level","zhiWu","skill","mai","chengJiu","shengWang","boss","share"];
      
      private var _sortField:String = "name";
      
      private var _fireBtn:MButton3;
      
      private var _memberList:Array;
      
      private var _memberSelectBox:MComboBox;
      
      public var list:List;
      
      private var _exitBtn:MButton3;
      
      private var _addMemberBtn:MButton3;
      
      public var checkBox:MCheckBox;
      
      private var _isManager:Boolean;
      
      private var _yeComboBox:MComboBox;
      
      private var _pageComponent:PageComponent;
      
      private var _disbandBtn:MButton3;
      
      private var _viewSource:Array;
      
      private var listSkin:DisplayObject;
      
      private var _meiYeLabel:MGlowLabel;
      
      public var isInit:Boolean;
      
      private var _isDesending:Boolean;
      
      private var _xianShiLabel:MGlowLabel;
      
      public function FamillyMembersWindow()
      {
         super(650,370,true);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         ProgressView.hideProgress(this);
      }
      
      private function applyFilter() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         this._viewSource = new Array();
         switch(this._memberSelectBox.selectedIndex)
         {
            case 0:
               this._viewSource = this._viewSource.concat(this._memberList);
               break;
            case 1:
               _loc1_ = int(this._memberList.length);
               _loc2_ = 0;
               while(_loc2_ < _loc1_)
               {
                  if(this._memberList[_loc2_].channelId > -1)
                  {
                     this._viewSource.push(this._memberList[_loc2_]);
                  }
                  _loc2_++;
               }
               break;
            case 2:
               _loc1_ = int(this._memberList.length);
               _loc2_ = 0;
               while(_loc2_ < _loc1_)
               {
                  if(this._memberList[_loc2_].channelId < 0)
                  {
                     this._viewSource.push(this._memberList[_loc2_]);
                  }
                  _loc2_++;
               }
         }
      }
      
      private function memberSelectionChangeHandler(param1:Event) : void
      {
         this.applyFilter();
         this.applyFenYe();
         this.updateCurrentPage();
      }
      
      private function getPage(param1:int) : Array
      {
         var _loc2_:int = (param1 - 1) * this._pageComponent.pageItems;
         var _loc3_:int = _loc2_ + this._pageComponent.pageItems;
         if(_loc2_ >= this._viewSource.length)
         {
            return this.getPage(param1 - 1);
         }
         if(_loc3_ > this._viewSource.length)
         {
            _loc3_ = int(this._viewSource.length);
         }
         return this._viewSource.slice(_loc2_,_loc3_);
      }
      
      private function updateList() : void
      {
         this.applyFilter();
         this.applySort();
         this.applyFenYe(this._pageComponent.currentPage);
         this.updateCurrentPage();
      }
      
      private function checkBoxChangeHandler(param1:Event) : void
      {
         var _loc2_:CharacterConfig = CharacterConfig.getInstance();
         _loc2_.banghuiAutoAcceptMember = this.checkBox.selected;
         _loc2_.synch();
      }
      
      override protected function createChildren() : void
      {
         var _loc3_:DisplayObject = null;
         super.createChildren();
         title = CN.FAMILLY_MEMBERS_WINDOW_TITLE;
         this.listSkin = new MPane_background();
         this.listSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this.listSkin.height = _contentBg.height - UIConfig.BORDER_GAP - 30;
         this.listSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this.listSkin.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(this.listSkin);
         var _loc1_:Point = new Point();
         _loc1_.x = this.listSkin.x + UIConfig.BORDER_GAP;
         _loc1_.y = this.listSkin.y + UIConfig.BORDER_GAP;
         var _loc2_:Number = 70;
         this.createSanJiaoLable(LABEL_STRINGS[0],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[0]);
         _loc1_.x += _loc2_;
         _loc2_ = 55;
         this.createSanJiaoLable(LABEL_STRINGS[1],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[1]);
         _loc1_.x += _loc2_;
         _loc2_ = 65;
         this.createSanJiaoLable(LABEL_STRINGS[2],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[2]);
         _loc1_.x += _loc2_;
         _loc2_ = 70;
         this.createSanJiaoLable(LABEL_STRINGS[3],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[3]);
         _loc1_.x += _loc2_;
         _loc2_ = 70;
         this.createSanJiaoLable(LABEL_STRINGS[4],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[4]);
         _loc1_.x += _loc2_;
         _loc2_ = 70;
         this.createSanJiaoLable(LABEL_STRINGS[5],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[5]);
         _loc1_.x += _loc2_;
         _loc2_ = 70;
         this.createSanJiaoLable(LABEL_STRINGS[6],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[6]);
         _loc1_.x += _loc2_;
         _loc2_ = 70;
         this.createSanJiaoLable(LABEL_STRINGS[7],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[7]);
         _loc1_.x += _loc2_;
         _loc2_ = 70;
         this.createSanJiaoLable(LABEL_STRINGS[8],_loc1_,_loc2_,this.clickSanJiaoLabelHandler,SORT_FIELDS[8],false);
         _loc3_ = new LineHPicF();
         _loc3_.width = this.listSkin.width - UIConfig.BORDER_GAP * 2;
         _loc3_.x = this.listSkin.x + UIConfig.BORDER_GAP;
         _loc3_.y = _loc1_.y + 20;
         addChild(_loc3_);
         this.list = new List();
         this.list.x = _loc3_.x;
         this.list.y = _loc3_.y + 4;
         this.list.width = _loc3_.width;
         this.list.height = this.listSkin.height + this.listSkin.y - this.list.y - 3;
         this.list.rowHeight = 23;
         this.list.setStyle("cellRenderer",FamillyMemberItemRender);
         addChild(this.list);
         this._meiYeLabel = new MGlowLabel();
         this._meiYeLabel.color = 16777215;
         this._meiYeLabel.text = CN.FAMILLY_GONGXIAN_WINDOW_PAGE_COMPONENT;
         this._meiYeLabel.adjustContent = false;
         this._meiYeLabel.width = 28;
         this._meiYeLabel.setPosition(_loc3_.x + 10,this.list.y + this.list.height + 6);
         addChild(this._meiYeLabel);
         this._yeComboBox = new MComboBox();
         this._yeComboBox.width = 60;
         this._yeComboBox.dataProvider = new DataProvider(UIConfig.fenYeSelection);
         this._yeComboBox.x = this._meiYeLabel.x + this._meiYeLabel.width + 2;
         this._yeComboBox.y = this._meiYeLabel.y;
         addChild(this._yeComboBox);
         this._yeComboBox.addEventListener(Event.CHANGE,this.yeBoxChangeHandler,false,0,true);
         this._xianShiLabel = new MGlowLabel();
         this._xianShiLabel.color = 16777215;
         this._xianShiLabel.text = CN.FAMILLY_LIST_WINDOW_SHOW;
         this._xianShiLabel.adjustContent = false;
         this._xianShiLabel.width = 28;
         this._xianShiLabel.setPosition(this._yeComboBox.x + this._yeComboBox.width + 20,this._meiYeLabel.y);
         addChild(this._xianShiLabel);
         this._memberSelectBox = new MComboBox();
         this._memberSelectBox.width = 60;
         this._memberSelectBox.dataProvider = new DataProvider([CN.FAMILLY_MEMBERS_ALL,CN.FAMILLY_MEMBERS_ONLINE,CN.FAMILLY_MEMBERS_OFFLINE]);
         this._memberSelectBox.x = this._xianShiLabel.x + this._xianShiLabel.width + 2;
         this._memberSelectBox.y = this._yeComboBox.y;
         addChild(this._memberSelectBox);
         this._memberSelectBox.addEventListener(Event.CHANGE,this.memberSelectionChangeHandler,false,0,true);
         this.checkBox = new MCheckBoxF();
         this.checkBox.x = this._memberSelectBox.x + this._memberSelectBox.width + 75;
         this.checkBox.y = this._yeComboBox.y;
         this.checkBox.isScale9Grid = false;
         this.checkBox.width = 345;
         this.checkBox.text = CN.FAMILLY_MEMBERS_BANGZHU_SHEZHI;
         addChild(this.checkBox);
         this.checkBox.selected = true;
         this.checkBox.addEventListener(MouseEvent.CLICK,this.checkBoxChangeHandler,false,0,true);
         this._pageComponent = new PageComponent(0);
         this._pageComponent.x = (_width - this._pageComponent.width) / 2;
         this._pageComponent.y = _height - this._pageComponent.height - UIConfig.BORDER_GAP;
         addChild(this._pageComponent);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.updatePageHanlder,false,0,true);
         this._fireBtn = new MButtonF();
         this._fireBtn.width = UIConfig.btn_width_four;
         this._fireBtn.text = CN.FAMILLY_MEMBERS_KAICHU_CHUZU;
         this._fireBtn.x = this._pageComponent.x - this._fireBtn.width - 15;
         this._fireBtn.y = _height - this._fireBtn.height - UIConfig.BORDER_GAP;
         addChild(this._fireBtn);
         this._fireBtn.addEventListener(MouseEvent.CLICK,this.fireMemberHandler,false,0,true);
         this._addMemberBtn = new MButtonF();
         this._addMemberBtn.width = UIConfig.btn_width_four;
         this._addMemberBtn.text = CN.FAMILLY_MEMBERS_ADD_CHENGYUAN;
         this._addMemberBtn.x = this._fireBtn.x - this._addMemberBtn.width - 5;
         this._addMemberBtn.y = this._fireBtn.y;
         addChild(this._addMemberBtn);
         this._addMemberBtn.addEventListener(MouseEvent.CLICK,this.addMemberHandler,false,0,true);
         this._disbandBtn = new MButtonF();
         this._disbandBtn.width = UIConfig.btn_width_four;
         this._disbandBtn.text = CN.FAMILLY_MEMBERS_JIESAN_JIAZU;
         this._disbandBtn.x = this._pageComponent.x + this._pageComponent.width + 15;
         this._disbandBtn.y = this._fireBtn.y;
         addChild(this._disbandBtn);
         this._disbandBtn.addEventListener(MouseEvent.CLICK,this.disbandJiaZhuHandler,false,0,true);
         this._exitBtn = new MButtonF();
         this._exitBtn.width = UIConfig.btn_width_four;
         this._exitBtn.text = CN.FAMILLY_MEMBERS_TUICHU_JIAZU;
         this._exitBtn.x = this._disbandBtn.x + this._disbandBtn.width + 5;
         this._exitBtn.y = this._fireBtn.y;
         addChild(this._exitBtn);
         this._exitBtn.addEventListener(MouseEvent.CLICK,this.exitJiaZhuHandler,false,0,true);
      }
      
      private function yeBoxChangeHandler(param1:Event) : void
      {
         this.applyFenYe();
         this.updateCurrentPage();
      }
      
      private function updateCurrentPage() : void
      {
         this.list.dataProvider = new DataProvider(this.getPage(this._pageComponent.currentPage));
      }
      
      override public function initWindow() : void
      {
         var _loc1_:CharacterConfig = CharacterConfig.getInstance();
         this.checkBox.selected = _loc1_.banghuiAutoAcceptMember;
      }
      
      private function updatePageHanlder(param1:PageEvent) : void
      {
         this.updateCurrentPage();
      }
      
      private function applySort() : void
      {
         switch(this._sortField)
         {
            case SORT_FIELDS[0]:
               this._viewSource.sortOn("name",Array.CASEINSENSITIVE);
               break;
            case SORT_FIELDS[1]:
               this._viewSource.sortOn("level",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[2]:
               this._viewSource.sortOn("rank");
               break;
            case SORT_FIELDS[3]:
               this._viewSource.sortOn("skillValue",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[4]:
               this._viewSource.sortOn("maiValue",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[5]:
               this._viewSource.sortOn("chengjiuValue",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[6]:
               this._viewSource.sortOn("shengwangValue",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[7]:
               this._viewSource.sortOn("bossValue",Array.NUMERIC | Array.DESCENDING);
               break;
            case SORT_FIELDS[8]:
               this._viewSource.sortOn("contriValue",Array.NUMERIC | Array.DESCENDING);
         }
      }
      
      private function applyFenYe(param1:int = 1) : void
      {
         this._pageComponent.reset(this._viewSource.length,this._yeComboBox.selectedItem ? int(this._yeComboBox.selectedItem.data) : 10);
         this._pageComponent.currentPage = param1 > 0 ? param1 : 1;
      }
      
      public function sureToExit(param1:Object) : void
      {
         FamillyManager.getInstance().exitFamilly();
      }
      
      private function createSanJiaoLable(param1:String, param2:Point, param3:Number, param4:Function = null, param5:String = "", param6:Boolean = true) : void
      {
         var _loc8_:DisplayObject = null;
         var _loc7_:SanJiaoLabel = new SanJiaoLabel();
         _loc7_.setText(param1,param4,param3);
         _loc7_.x = param2.x;
         _loc7_.y = param2.y;
         _loc7_.sortField = param5;
         addChild(_loc7_);
         if(param6)
         {
            _loc8_ = new TableSeparatorLineF();
            _loc8_.x = param2.x + param3;
            _loc8_.y = param2.y;
            addChild(_loc8_);
         }
      }
      
      private function addMemberHandler(param1:Event) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.SEARCH_PLAYER_WINDOW);
      }
      
      private function fireMemberHandler(param1:Event) : void
      {
         if(this.list.selectedItem)
         {
            FamillyManager.getInstance().fireMember(this.list.selectedItem.id,this.list.selectedItem.name);
         }
      }
      
      public function update() : void
      {
         if(parent)
         {
            this._disbandBtn.enabled = this._isManager;
            this._exitBtn.enabled = !this._isManager;
            if(this._isManager || FamillyManager.getInstance().myFamillyInfo.rank == FamillyManager.RANK_FU_ZHU_ZHANG)
            {
               this._addMemberBtn.enabled = this._fireBtn.enabled = true;
            }
            else
            {
               this._addMemberBtn.enabled = this._fireBtn.enabled = false;
            }
            this.updateList();
         }
      }
      
      public function sureToDisband(param1:Object) : void
      {
         FamillyManager.getInstance().disbandFamilly();
      }
      
      public function initView() : void
      {
         if(!this.isInit)
         {
            ProgressView.showProgress(this);
            this.list.dataProvider = new DataProvider([]);
            this._yeComboBox.selectedIndex = 0;
            this._memberSelectBox.selectedIndex = 0;
            this.isInit = true;
         }
      }
      
      public function setMembers(param1:Array, param2:Boolean) : void
      {
         ProgressView.hideProgress(this);
         this._isManager = param2;
         this.checkBox.visible = this._isManager;
         this._memberList = param1;
         this.update();
      }
      
      public function clickSanJiaoLabelHandler(param1:SanJiaoLabel) : void
      {
         this._sortField = param1.sortField;
         this._isDesending = !param1.selected;
         this.applySort();
         this.updateCurrentPage();
      }
      
      private function disbandJiaZhuHandler(param1:Event) : void
      {
         FamillyPopUpWindow.popUpWindow(CN.FAMILLY_MEMBERS_JIESAN_JIAZU_OK,null,this.sureToDisband,CN.FAMILLY_MEMBERS_JIESANK);
      }
      
      private function exitJiaZhuHandler(param1:Event) : void
      {
         FamillyPopUpWindow.popUpWindow(CN.FAMILLY_MEMBERS_TUICHU_JIAZU_OK,null,this.sureToExit,CN.FAMILLY_MEMBERS_TUICHU);
      }
   }
}

