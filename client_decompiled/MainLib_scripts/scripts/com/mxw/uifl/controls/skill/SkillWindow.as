package com.mxw.uifl.controls.skill
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MTabButton;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.events.SkillWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import gs.TweenLite;
   
   public class SkillWindow extends MWindow
   {
      
      private static const SKILL_PANE_X:int = 11;
      
      private static const SKILL_PANE_Y:int = 65;
      
      private var _data:Object;
      
      public var tabBtn1:MTabButton;
      
      public var stateBtn:MButton3;
      
      public var tabBtn3:MTabButton;
      
      public var tabBtn4:MTabButton;
      
      public var tabBtn2:MTabButton;
      
      public var tabBtn5:MTabButton;
      
      private var selectedCell:SkillCell;
      
      public var _isMyself:Boolean = true;
      
      private var panes:Array;
      
      public var skillStatesPane:SkillStatesPane;
      
      private var isLoaded2:Boolean = false;
      
      private var isLoaded3:Boolean = false;
      
      private var isLoaded4:Boolean = false;
      
      private var isLoaded5:Boolean = false;
      
      private var _totalFloor:int;
      
      private var tabBtns:Array;
      
      private var isLoaded:Boolean = false;
      
      private var canStudySkillId:int = -1;
      
      public var detailPane:SkillDetailPane;
      
      private var tabBtnNameS:Array;
      
      private var maskPane:Sprite;
      
      public var skillPane1:SkillPane1;
      
      public var skillPane2:SkillPane2;
      
      public var skillPane3:SkillPane3;
      
      public var skillPane4:SkillPane4;
      
      public var skillPane5:SkillPane5;
      
      public function SkillWindow()
      {
         super();
         dats = [ImgType.JinengShu];
         this.init();
      }
      
      private function __onTabBtnClick(param1:MouseEvent) : void
      {
         this.changeTab(param1.currentTarget as MTabButton);
      }
      
      private function init() : void
      {
         var _loc3_:MTabButton = null;
         title = CN.SKILL;
         this.tabBtn5 = new SkillWindowTabButtonF();
         this.tabBtn5.y = this.tabBtn1.y;
         addChild(this.tabBtn5);
         this.tabBtn1.visible = this.tabBtn2.visible = this.tabBtn3.visible = this.tabBtn4.visible = this.tabBtn5.visible = false;
         this.tabBtnNameS = [];
         this.tabBtns = [this.tabBtn1,this.tabBtn2,this.tabBtn4,this.tabBtn3,this.tabBtn5];
         this.tabBtnNameS = CN.SKILL_TAB_BTN_TEXTS;
         this.filtrateTabBtn();
         this.tabBtn1.width = UIConfig.btn_width_four;
         this.tabBtn2.width = UIConfig.btn_width_four;
         this.tabBtn3.width = UIConfig.btn_width_four;
         this.tabBtn4.width = UIConfig.btn_width_four;
         this.tabBtn5.width = UIConfig.btn_width_four;
         this.panes = [null,null,null,null,null];
         var _loc1_:int = int(this.tabBtns.length);
         var _loc2_:int = this.tabBtn1.x;
         var _loc4_:int = 0;
         while(_loc4_ < _loc1_)
         {
            _loc3_ = this.tabBtns[_loc4_];
            _loc3_.text = this.tabBtnNameS[_loc4_];
            _loc3_.isScale9Grid = false;
            _loc3_.visible = true;
            _loc3_.x = _loc2_;
            _loc3_.addEventListener(MouseEvent.CLICK,this.__onTabBtnClick,false,0,true);
            _loc2_ += _loc3_.width + 1;
            _loc4_++;
         }
         this.tabBtn1.enabled = false;
         this.stateBtn.text = CN.SKILL_STATE;
         this.stateBtn.isScale9Grid = false;
         this.stateBtn.width = UIConfig.btn_width_four;
         this.stateBtn.x = this.width - this.stateBtn.width - 10;
         this.stateBtn.visible = false;
         this.stateBtn.addEventListener(MouseEvent.CLICK,this.__onStateBtnClick,false,0,true);
         EventManager.addEventListener(SkillWindowEvent.UI_SHOW_DETAIL,this.showSkillDetail);
         UpgradeAllSkillsToLimit.attach(this);
      }
      
      override public function initWindow() : void
      {
         if(!this.detailPane)
         {
            this.detailPane = new SkillDetailPaneF();
            this.detailPane.x = 242;
            this.detailPane.y = 65;
            this.detailPane.isMyself(this._isMyself);
            addChild(this.detailPane);
         }
         if(API.dataCenter.isDataForSkillReady())
         {
            this.setData(API.dataCenter.getDataForSkill());
            this.initData();
         }
      }
      
      public function initData2() : void
      {
         if(!this.skillPane2)
         {
            this.skillPane2 = new SkillPane2F();
            this.skillPane2._isMyself = this._isMyself;
            this.skillPane2.x = SKILL_PANE_X;
            this.skillPane2.y = SKILL_PANE_Y;
            addChildAt(this.skillPane2,getChildIndex(this.tabBtn1));
            this.panes[this.tabBtns.indexOf(this.tabBtn2)] = this.skillPane2;
            this.skillPane2.setData(this._data.groups2,!this.tabBtn2.enabled);
         }
         if(!this.isLoaded2)
         {
            this.skillPane2.setIcon();
            this.isLoaded2 = true;
         }
      }
      
      public function initData3() : void
      {
         if(!this.skillPane3)
         {
            this.skillPane3 = new SkillPane3F();
            this.skillPane3._isMyself = this._isMyself;
            this.skillPane3.x = SKILL_PANE_X;
            this.skillPane3.y = SKILL_PANE_Y;
            addChildAt(this.skillPane3,getChildIndex(this.tabBtn1));
            this.panes[this.tabBtns.indexOf(this.tabBtn3)] = this.skillPane3;
            if(this._data.hasOwnProperty("groups3"))
            {
               this.skillPane3.setData(this._data.groups3,!this.tabBtn3.enabled);
            }
         }
         if(!this.isLoaded3)
         {
            this.skillPane3.setIcon();
            this.isLoaded3 = true;
         }
      }
      
      public function initData4(param1:Boolean = false) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(param1)
         {
            _loc2_ = int(this.tabBtns.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               this.tabBtns[_loc3_].enabled = this.tabBtns[_loc3_].text != this.tabBtn4.text;
               if(this.panes[_loc3_])
               {
                  this.panes[_loc3_].visible = this.tabBtns[_loc3_].text == this.tabBtn4.text;
               }
               _loc3_++;
            }
         }
         if(!this.skillPane4)
         {
            this.skillPane4 = new SkillPane4F();
            this.skillPane4._isMyself = this._isMyself;
            this.skillPane4.x = SKILL_PANE_X;
            this.skillPane4.y = SKILL_PANE_Y;
            addChildAt(this.skillPane4,getChildIndex(this.tabBtn1));
            this.panes[this.tabBtns.indexOf(this.tabBtn4)] = this.skillPane4;
            if(this._data.hasOwnProperty("groups4"))
            {
               this.skillPane4.setData(this._data.groups4,!this.tabBtn4.enabled);
            }
         }
         if(!this.isLoaded4)
         {
            this.skillPane4.setIcon();
            this.isLoaded4 = true;
         }
      }
      
      public function initData5() : void
      {
         if(!this.skillPane5)
         {
            this.skillPane5 = new SkillPane5();
            this.skillPane5._isMyself = this._isMyself;
            this.skillPane5.x = SKILL_PANE_X;
            this.skillPane5.y = SKILL_PANE_Y;
            addChildAt(this.skillPane5,getChildIndex(this.tabBtn1));
            this.panes[this.tabBtns.indexOf(this.tabBtn5)] = this.skillPane5;
            if(this._data.hasOwnProperty("groups5"))
            {
               this.skillPane5.setData(this._data.groups5,!this.tabBtn5.enabled);
            }
         }
         if(!this.isLoaded5)
         {
            this.skillPane5.setIcon();
            this.isLoaded5 = true;
         }
      }
      
      public function setTotalFloor(param1:int) : void
      {
         this._totalFloor = param1;
         if(this.skillStatesPane)
         {
            this.skillStatesPane.updateData(param1);
         }
         this.stateBtn.visible = param1 >= 50;
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
         this.initData();
         if(this.skillPane1)
         {
            this.skillPane1.setData(param1.groups1,!this.tabBtn1.enabled);
         }
         if(this.skillPane2)
         {
            this.skillPane2.setData(param1.groups2,!this.tabBtn2.enabled);
         }
         if(Boolean(this.skillPane3) && param1.hasOwnProperty("groups3"))
         {
            this.skillPane3.setData(param1.groups3,!this.tabBtn3.enabled);
         }
         if(Boolean(this.skillPane4) && param1.hasOwnProperty("groups4"))
         {
            this.skillPane4.setData(param1.groups4,!this.tabBtn4.enabled);
         }
         if(Boolean(this.skillPane5) && param1.hasOwnProperty("groups5"))
         {
            this.skillPane5.setData(param1.groups5,!this.tabBtn5.enabled);
         }
         this.setTotalFloor(API.dataCenter.getTotalSkillLevel());
      }
      
      private function getSkillPaneIndexByBookId(param1:int) : int
      {
         var _loc2_:Object = null;
         if(param1 != -1 && Boolean(this._data))
         {
            if(this._data.hasOwnProperty("groups1") && Boolean(this._data.groups1))
            {
               for each(_loc2_ in this._data.groups1)
               {
                  if(_loc2_.studyReqSkillId == param1)
                  {
                     return 0;
                  }
               }
            }
            if(this._data.hasOwnProperty("groups2") && Boolean(this._data.groups2))
            {
               for each(_loc2_ in this._data.groups2)
               {
                  if(_loc2_.studyReqSkillId == param1)
                  {
                     return 1;
                  }
               }
            }
            if(this._data.hasOwnProperty("groups3") && Boolean(this._data.groups3))
            {
               for each(_loc2_ in this._data.groups3)
               {
                  if(_loc2_.studyReqSkillId == param1)
                  {
                     return 2;
                  }
               }
            }
            if(this._data.hasOwnProperty("groups4") && Boolean(this._data.groups4))
            {
               for each(_loc2_ in this._data.groups4)
               {
                  if(_loc2_.studyReqSkillId == param1)
                  {
                     return 3;
                  }
               }
            }
            if(this._data.hasOwnProperty("groups5") && Boolean(this._data.groups5))
            {
               for each(_loc2_ in this._data.groups5)
               {
                  if(_loc2_.studyReqSkillId == param1)
                  {
                     return 4;
                  }
               }
            }
         }
         return 0;
      }
      
      private function getSkillPaneIndexById(param1:int) : int
      {
         var _loc2_:Object = null;
         if(param1 != -1 && Boolean(this._data))
         {
            if(this._data.hasOwnProperty("groups1") && Boolean(this._data.groups1))
            {
               for each(_loc2_ in this._data.groups1)
               {
                  if(_loc2_.id == param1)
                  {
                     return 0;
                  }
               }
            }
            if(this._data.hasOwnProperty("groups2") && Boolean(this._data.groups2))
            {
               for each(_loc2_ in this._data.groups2)
               {
                  if(_loc2_.id == param1)
                  {
                     return 1;
                  }
               }
            }
            if(this._data.hasOwnProperty("groups3") && Boolean(this._data.groups3))
            {
               for each(_loc2_ in this._data.groups3)
               {
                  if(_loc2_.id == param1)
                  {
                     return 2;
                  }
               }
            }
            if(this._data.hasOwnProperty("groups4") && Boolean(this._data.groups4))
            {
               for each(_loc2_ in this._data.groups4)
               {
                  if(_loc2_.id == param1)
                  {
                     return 3;
                  }
               }
            }
            if(this._data.hasOwnProperty("groups5") && Boolean(this._data.groups5))
            {
               for each(_loc2_ in this._data.groups5)
               {
                  if(_loc2_.id == param1)
                  {
                     return 4;
                  }
               }
            }
         }
         return 0;
      }
      
      private function onFinishTween() : void
      {
         this.stateBtn.enabled = true;
      }
      
      private function __onStateBtnClick(param1:MouseEvent) : void
      {
         if(!this.skillStatesPane)
         {
            this.skillStatesPane = new SkillStatesPaneF();
            this.skillStatesPane.x = background.width;
            this.skillStatesPane.y = this.detailPane.y;
            addChild(this.skillStatesPane);
         }
         if(!this.maskPane)
         {
            this.maskPane = BaseUtil.createMask(this,this.skillStatesPane,this.detailPane.x,this.detailPane.y);
         }
         this.stateBtn.enabled = false;
         if(this.skillStatesPane.x >= background.width)
         {
            this.skillStatesPane.updateData(this._totalFloor);
            TweenLite.to(this.skillStatesPane,0.6,{
               "x":this.detailPane.x,
               "onComplete":this.onFinishTween
            });
            TweenLite.to(this.detailPane,0.6,{"alpha":0});
         }
         else
         {
            TweenLite.to(this.skillStatesPane,0.6,{
               "x":background.width,
               "onComplete":this.onFinishTween
            });
            TweenLite.to(this.detailPane,0.6,{"alpha":1});
         }
      }
      
      override public function get width() : Number
      {
         return background.width;
      }
      
      public function setStudyState(param1:int = -1) : void
      {
         var _loc3_:Object = null;
         var _loc2_:Object = API.dataCenter.getDataForSkill();
         for each(_loc3_ in _loc2_.groups1)
         {
            if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy))
            {
               this.skillPane1.setStudyState(_loc3_.id);
            }
         }
         if(this.skillPane2)
         {
            for each(_loc3_ in _loc2_.groups2)
            {
               if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy))
               {
                  this.skillPane2.setStudyState(_loc3_.id);
               }
            }
         }
         if(this.skillPane4)
         {
            for each(_loc3_ in _loc2_.groups4)
            {
               if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy))
               {
                  this.skillPane4.setStudyState(_loc3_.id);
               }
            }
         }
         if(this.skillPane5)
         {
            for each(_loc3_ in _loc2_.groups5)
            {
               if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy))
               {
                  this.skillPane5.setStudyState(_loc3_.id);
               }
            }
         }
      }
      
      override protected function onDatReady() : void
      {
         if(this.detailPane)
         {
            this.detailPane.onDatReady();
         }
      }
      
      public function refreshUpgradeState() : void
      {
         this.skillPane1.refreshUpgradeState();
         if(this.skillPane2)
         {
            this.skillPane2.refreshUpgradeState();
         }
         if(this.skillPane4)
         {
            this.skillPane4.refreshUpgradeState();
         }
         if(this.skillPane5)
         {
            this.skillPane5.refreshUpgradeState();
         }
      }
      
      public function isMyself(param1:Boolean = true) : void
      {
         this._isMyself = param1;
      }
      
      private function filtrateTabBtn() : void
      {
         var _loc1_:int = 0;
         if(SwitchController.FAMILYSKILL_OFF)
         {
            _loc1_ = this.tabBtns.indexOf(this.tabBtn4);
            this.tabBtns.splice(_loc1_,1);
            this.tabBtnNameS.splice(_loc1_,1);
         }
      }
      
      public function updateSingleData(param1:Object) : void
      {
         this.skillPane1.updateSingleData(param1);
         if(this.skillPane2)
         {
            this.skillPane2.updateSingleData(param1);
         }
         if(this.skillPane4)
         {
            this.skillPane4.updateSingleData(param1);
         }
         if(this.skillPane3)
         {
            this.skillPane3.updateSingleData(param1);
         }
         if(this.skillPane5)
         {
            this.skillPane5.updateSingleData(param1);
         }
         if(Boolean(this.selectedCell) && Boolean(this.selectedCell.getCellValue()) && this.selectedCell.getCellValue().id == param1.id)
         {
            this.detailPane.setData(param1,!this.tabBtn3.enabled);
         }
      }
      
      private function changeTab(param1:MTabButton) : void
      {
         if(!API.dataCenter.isDataForSkillReady())
         {
            return;
         }
         var _loc2_:int = int(this.tabBtns.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this.tabBtns[_loc3_].enabled = this.tabBtns[_loc3_].text != param1.text;
            if(this.panes[_loc3_])
            {
               this.panes[_loc3_].visible = this.tabBtns[_loc3_].text == param1.text;
            }
            _loc3_++;
         }
         if(this.tabBtn2.text == param1.text)
         {
            this.initData2();
         }
         if(this.tabBtn3.text == param1.text)
         {
            this.initData3();
         }
         if(this.tabBtn4.text == param1.text)
         {
            this.initData4();
         }
         if(this.tabBtn5.text == param1.text)
         {
            this.initData5();
         }
      }
      
      public function refreshDetailData() : void
      {
         this.detailPane.refreshDetailData();
      }
      
      public function initData() : void
      {
         if(!this.skillPane1)
         {
            this.skillPane1 = new SkillPane1F();
            this.skillPane1._isMyself = this._isMyself;
            this.skillPane1.x = SKILL_PANE_X;
            this.skillPane1.y = SKILL_PANE_Y;
            addChildAt(this.skillPane1,getChildIndex(this.tabBtn1));
            this.panes[this.tabBtns.indexOf(this.tabBtn1)] = this.skillPane1;
            this.skillPane1.setData(this._data.groups1,!this.tabBtn1.enabled);
         }
         if(!this.isLoaded)
         {
            this.skillPane1.setIcon();
            this.isLoaded = true;
         }
      }
      
      public function selectCanStudySkill(param1:int) : void
      {
         this.canStudySkillId = param1;
         var _loc2_:int = this.getSkillPaneIndexByBookId(param1);
         var _loc3_:SkillPane = this.getSkillPane(_loc2_);
         if(_loc3_)
         {
            _loc3_.selectCanStudySkill(param1);
         }
      }
      
      private function showSkillDetail(param1:SkillWindowEvent) : void
      {
         if(this.selectedCell)
         {
            this.selectedCell.selected = false;
         }
         this.selectedCell = param1.cell;
         this.selectedCell.selected = true;
         if(this.detailPane)
         {
            this.detailPane.setData(param1.data,!this.tabBtn3.enabled);
         }
         API.dataCenter.selectedSkill = param1.data.id;
      }
      
      private function eventSelectCanStudySkill(param1:SkillWindowEvent) : void
      {
         if(this.canStudySkillId != -1)
         {
            this.selectCanStudySkill(this.canStudySkillId);
         }
      }
      
      public function selectCanUpgradeSkill(param1:int) : void
      {
         var _loc2_:int = this.getSkillPaneIndexById(param1);
         var _loc3_:SkillPane = this.getSkillPane(_loc2_);
         if(_loc3_)
         {
            _loc3_.selectCanUpgradeSkill(param1);
         }
      }
      
      private function getSkillPane(param1:int) : SkillPane
      {
         var _loc2_:SkillPane = null;
         var _loc3_:MTabButton = null;
         if(param1 == 0)
         {
            _loc2_ = this.skillPane1;
            _loc3_ = this.tabBtn1;
         }
         else if(param1 == 1)
         {
            this.initData2();
            _loc2_ = this.skillPane2;
            _loc3_ = this.tabBtn2;
         }
         else if(param1 == 2)
         {
            this.initData3();
            _loc2_ = this.skillPane3;
            _loc3_ = this.tabBtn3;
         }
         else if(param1 == 3)
         {
            this.initData4();
            _loc2_ = this.skillPane4;
            _loc3_ = this.tabBtn4;
         }
         else if(param1 == 4)
         {
            this.initData5();
            _loc2_ = this.skillPane5;
            _loc3_ = this.tabBtn5;
         }
         this.changeTab(_loc3_);
         return _loc2_;
      }
   }
}

