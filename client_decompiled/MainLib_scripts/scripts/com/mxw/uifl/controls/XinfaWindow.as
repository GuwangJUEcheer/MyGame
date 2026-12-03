package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.skill.SkillCell;
   import com.mxw.uifl.events.XinfaWindowEvent;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class XinfaWindow extends MWindow
   {
      
      private var cancelBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var skillScrollPane:ScrollPane;
      
      private var _height:int = 90;
      
      private var selectXinfaTf:TextField;
      
      private var cellArr:Array;
      
      private var okBtn:MButton3;
      
      private var wenxintishiTf:TextField;
      
      private var selectSkillIocn:SkillCell;
      
      private var selectSkillBtn:MButton3;
      
      private var wenxintishiBox:Box;
      
      private var data:Array;
      
      private var sayBox:Box;
      
      private var skillLevel:MLabel;
      
      private var selectXinfaBox:Box;
      
      private var skillName:MLabel;
      
      private var sayTf:TextField;
      
      private var cellContainer:Sprite;
      
      public function XinfaWindow()
      {
         super();
         this.init();
         this.setMouseEvent();
      }
      
      private function onClickSkillBtn(param1:MouseEvent) : void
      {
         if(this.data.length > 0)
         {
            if(this.skillScrollPane.parent)
            {
               this.removeChild(this.skillScrollPane);
            }
            else
            {
               this.addChild(this.skillScrollPane);
            }
         }
      }
      
      public function setSeleclSkillData(param1:Object) : void
      {
         if(Boolean(param1) && param1.id != 0)
         {
            this.cleanSelectSkillCell();
            this.selectSkillIocn.setCellValue(param1);
            this.selectSkillIocn.setSkillIcon();
            this.skillName.text = param1.name;
            this.skillLevel.text = CN.CURRENT_CENGSHU + param1.floor;
         }
         this.setData();
      }
      
      private function onClickOkBtn(param1:MouseEvent) : void
      {
         var _loc2_:XinfaWindowEvent = null;
         if(this.selectSkillIocn.getCellValue())
         {
            if(param1.target == this.okBtn)
            {
               _loc2_ = new XinfaWindowEvent(XinfaWindowEvent.XINFA_XIULIAN_OK);
            }
            else
            {
               _loc2_ = new XinfaWindowEvent(XinfaWindowEvent.XINFA_XIULIAN_CANCEL);
            }
            _loc2_.skillId = this.selectSkillIocn.getCellValue().id;
            EventManager.dispatchEvent(_loc2_);
         }
         if(this.skillScrollPane.parent)
         {
            this.removeChild(this.skillScrollPane);
         }
         this.onCloseBtnClick(null);
      }
      
      private function init() : void
      {
         this.newBackgruond();
         title = CN.XINFA_WINDOW_TITLE;
         this.selectSkillBtn = new MArrowBtnF();
         this.selectSkillBtn.selected = true;
         this.selectSkillBtn.x = 133;
         this.selectSkillBtn.y = 125;
         addChild(this.selectSkillBtn);
         this.okBtn = new MButtonF();
         this.okBtn.x = 45;
         this.okBtn.y = 267;
         this.okBtn.width = UIConfig.btn_width_four;
         this.okBtn.text = CN.COMMON_OK;
         addChild(this.okBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.x = 180;
         this.cancelBtn.y = 267;
         this.cancelBtn.width = UIConfig.btn_width_four;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         addChild(this.cancelBtn);
         this.skillName = BaseUtil.getLabel("",16773120,true);
         this.setLabel(this.skillName,154,105,108,18);
         this.skillLevel = BaseUtil.getLabel("",16748800,true);
         this.setLabel(this.skillLevel,154,127,108,18);
         this.selectXinfaBox = new Box();
         this.selectXinfaBox.x = 20;
         this.selectXinfaBox.y = 109;
         this.selectXinfaBox.setSize(68,36);
         addChild(this.selectXinfaBox);
         this.selectXinfaTf = new TextField();
         this.selectXinfaTf.width = 68;
         this.selectXinfaTf.wordWrap = this.selectXinfaTf.multiline = true;
         this.selectXinfaTf.mouseEnabled = this.selectXinfaTf.selectable = false;
         this.selectXinfaTf.htmlText = CN.SELECT_TYPE_XINFA;
         this.selectXinfaTf.height = this.selectXinfaTf.textHeight + 6;
         this.selectXinfaTf.filters = BaseUtil.getGlowFilter();
         this.selectXinfaBox.addContentChild(this.selectXinfaTf);
         this.sayBox = new Box();
         this.sayBox.x = 20;
         this.sayBox.y = 49;
         this.sayBox.setSize(242,40);
         addChild(this.sayBox);
         this.sayTf = new TextField();
         this.sayTf.width = 242;
         this.sayTf.wordWrap = this.sayTf.multiline = true;
         this.sayTf.htmlText = CN.XINFA_SAY;
         this.sayTf.height = this.sayTf.textHeight + 6;
         this.sayTf.filters = BaseUtil.getGlowFilter();
         this.sayTf.mouseEnabled = this.sayTf.selectable = false;
         this.sayBox.addContentChild(this.sayTf);
         this.wenxintishiBox = new Box();
         this.wenxintishiBox.x = 20;
         this.wenxintishiBox.y = 159;
         this.wenxintishiBox.setSize(242,96);
         addChild(this.wenxintishiBox);
         this.wenxintishiTf = new TextField();
         this.wenxintishiTf.width = 242;
         this.wenxintishiTf.wordWrap = this.wenxintishiTf.multiline = true;
         this.wenxintishiTf.mouseEnabled = this.wenxintishiTf.selectable = false;
         this.wenxintishiTf.htmlText = CN.WENXIN_TISHI;
         this.wenxintishiTf.height = this.wenxintishiTf.textHeight + 6;
         this.wenxintishiTf.filters = BaseUtil.getGlowFilter();
         this.wenxintishiTf.mouseEnabled = this.wenxintishiTf.selectable = false;
         this.wenxintishiBox.addContentChild(this.wenxintishiTf);
         this.data = [];
         this.selectSkillIocn = new SkillCellF();
         this.selectSkillIocn.x = 92;
         this.selectSkillIocn.y = 106;
         this.selectSkillIocn.floorText.text = "";
         addChild(this.selectSkillIocn);
         this.skillScrollPane = new ScrollPane();
         this.skillScrollPane.x = this.selectSkillIocn.x;
         this.skillScrollPane.y = 146;
         this.skillScrollPane.width = 57;
         this.skillScrollPane.height = this._height;
         this.cellContainer = new Sprite();
         this.skillScrollPane.source = this.cellContainer;
         this.skillScrollPane.verticalScrollPolicy = ScrollPolicy.ON;
         this.skillScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.skillScrollPane.update();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(parent)
         {
            this.parent.removeChild(this);
         }
         if(isDestroy)
         {
            while(numChildren > 0)
            {
               removeChildAt(0);
            }
            API.ui.content.destroyUIWindow(windowName);
         }
         if(this.skillScrollPane.parent)
         {
            this.removeChild(this.skillScrollPane);
         }
      }
      
      private function initCellCount(param1:int = 24) : void
      {
         var _loc2_:SkillCell = null;
         this.cellArr = [];
         while(this.cellContainer.numChildren > 0)
         {
            this.cellContainer.removeChildAt(this.cellContainer.numChildren - 1);
         }
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc2_ = new SkillCellF();
            _loc2_.x = 0;
            _loc2_.y = _loc2_.height * _loc3_ + 2;
            this.cellContainer.addChild(_loc2_);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onClickSkill);
            this.cellArr.push(_loc2_);
            _loc3_++;
         }
         this.skillScrollPane.update();
      }
      
      private function onClickSkill(param1:MSpriteEvent) : void
      {
         this.setSeleclSkillData(SkillCell(param1.target).getCellValue());
         this.onClickSkillBtn(null);
      }
      
      private function newBackgruond() : void
      {
         background = new MWindow_background();
         background.width = 275;
         background.height = 295;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = 221;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = 90;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 164;
         addChild(this.background3);
      }
      
      private function cleanSelectSkillCell() : void
      {
         this.selectSkillIocn.removeData();
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function setMouseEvent() : void
      {
         this.okBtn.addEventListener(MouseEvent.CLICK,this.onClickOkBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickOkBtn);
         this.selectSkillBtn.addEventListener(MouseEvent.CLICK,this.onClickSkillBtn);
      }
      
      public function setData() : void
      {
         var _loc2_:int = 0;
         var _loc1_:Array = API.dataCenter.getFirstTypePassivizeSkills();
         if(_loc1_)
         {
            this.data = _loc1_;
            this.initCellCount(_loc1_.length);
            _loc2_ = 0;
            while(_loc2_ < _loc1_.length)
            {
               SkillCell(this.cellArr[_loc2_]).setCellValue(_loc1_[_loc2_]);
               SkillCell(this.cellArr[_loc2_]).setSkillIcon();
               _loc2_++;
            }
            this.selectSkillBtn.enabled = _loc1_.length > 0 ? true : false;
            this.skillScrollPane.height = _loc1_.length > 1 ? this._height : this._height >> 1;
            this.skillScrollPane.update();
         }
      }
   }
}

