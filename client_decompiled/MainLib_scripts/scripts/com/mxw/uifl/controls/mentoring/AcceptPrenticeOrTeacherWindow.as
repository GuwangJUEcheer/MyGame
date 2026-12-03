package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharXieOnlineInfo;
   import com.mxw.data.CharacterFullInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.char.EquipPane;
   import com.mxw.uifl.controls.friends.ShituListManage;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class AcceptPrenticeOrTeacherWindow extends UIWindow
   {
      
      public static const PRENTICE_TYPE:int = 1;
      
      public static const TEACHER_TYPE:int = 2;
      
      private var _equipPane:EquipPane;
      
      private var _jingyanValue:TextField;
      
      private var _background2:Sprite;
      
      private var _background3:Sprite;
      
      private var _listPanel:PrenticeOrTeacherListPanel;
      
      private var _shengwangValue:MLabel;
      
      private var _shituBtn:MButton3;
      
      private var _awardBtn_1:MButton3;
      
      private var _awardBtn_2:MButton3;
      
      private var _auto_accept:MCheckBox;
      
      private var _reputeShopBtn:MButton3;
      
      private var _auto_refuse:MCheckBox;
      
      private var _onlineTmie:OnLineLastWeekTimePanel;
      
      private var _type:int;
      
      private var _say:TextField;
      
      public function AcceptPrenticeOrTeacherWindow()
      {
         super(580,450);
      }
      
      public function setData() : void
      {
         if(this._type == PRENTICE_TYPE)
         {
            this._listPanel.updateView(ShituListManage.getIntance().tutorsArr);
            this._auto_accept.selected = ShituListManage.AUTO_ACCEPT_TEACHER == 1 ? true : false;
            this._auto_refuse.selected = ShituListManage.AUTO_REFUSE_TEACHER == 3 ? true : false;
         }
         else
         {
            this._auto_accept.selected = ShituListManage.AUTO_ACCEPT_PRENTICE == 1 ? true : false;
            this._auto_refuse.selected = ShituListManage.AUTO_REFUSE_PRENTICE == 3 ? true : false;
            this._listPanel.updateView(ShituListManage.getIntance().studentsArr);
         }
         this.setShengWangAndJingyanValue();
      }
      
      private function setDataOnlineTmie(param1:CharacterFullInfo, param2:CharXieOnlineInfo) : void
      {
         this._onlineTmie.setPiont(param1,param2);
      }
      
      public function init(param1:int) : void
      {
         this._type = param1;
         this.newBackground();
         this.newBtn();
         if(this._type == PRENTICE_TYPE)
         {
            title = LangUtil.get("WOYAO_BAISHI");
         }
         else
         {
            title = LangUtil.get("WOYAO_SHOUTU");
         }
         this._equipPane = new EquipPaneF();
         this._equipPane.isMyself = false;
         addChild(this._equipPane);
         this._listPanel = new PrenticeOrTeacherListPanel();
         addChild(this._listPanel);
         this._onlineTmie = new OnLineLastWeekTimePanel();
         addChild(this._onlineTmie);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.leading = 8;
         this._say = new TextField();
         this._say.wordWrap = this._say.multiline = true;
         this._say.mouseEnabled = this._say.selectable = false;
         this._say.filters = BaseUtil.getGlowFilter();
         this._say.width = 308;
         this._say.textColor = 16777215;
         this._say.setTextFormat(_loc2_);
         this._say.defaultTextFormat = _loc2_;
         this._say.htmlText = LangUtil.get("ACCEPTPRENTICE_OR_TEACHER_WINDOW_SAY");
         this._say.height = 60;
         addChild(this._say);
         this._jingyanValue = new TextField();
         this._jingyanValue.wordWrap = this._jingyanValue.multiline = true;
         this._jingyanValue.mouseEnabled = this._jingyanValue.selectable = false;
         this._jingyanValue.filters = BaseUtil.getGlowFilter();
         this._jingyanValue.textColor = 16777215;
         this._jingyanValue.width = 200;
         this._jingyanValue.htmlText = "";
         this._jingyanValue.setTextFormat(_loc2_);
         this._jingyanValue.defaultTextFormat = _loc2_;
         addChild(this._jingyanValue);
         this._shengwangValue = BaseUtil.getLabel("");
         this._shengwangValue.adjustContent = false;
         this._shengwangValue.htmlText = "";
         this._shengwangValue.width = 200;
         addChild(this._shengwangValue);
         this._auto_accept = new MCheckBoxF();
         this._auto_accept.isScale9Grid = false;
         this._auto_accept.width = 200;
         this._auto_accept.addEventListener(MouseEvent.MOUSE_UP,this.onClickCheckBox,false,0,true);
         if(this._type == PRENTICE_TYPE)
         {
            this._auto_accept.text = LangUtil.get("ACCEPTPRENTICE_OR_TEACHER_WINDOW_AUTO_ACCEPE_1");
         }
         else
         {
            this._auto_accept.text = LangUtil.get("ACCEPTPRENTICE_OR_TEACHER_WINDOW_AUTO_ACCEPE_2");
         }
         this._auto_accept.upTextColor = 65280;
         addChild(this._auto_accept);
         this._auto_refuse = new MCheckBoxF();
         this._auto_refuse.isScale9Grid = false;
         this._auto_refuse.width = 200;
         this._auto_refuse.addEventListener(MouseEvent.MOUSE_UP,this.onClickRefuseCheckBox,false,0,true);
         if(this._type == PRENTICE_TYPE)
         {
            this._auto_refuse.text = LangUtil.get("ACCEPTPRENTICE_OR_TEACHER_WINDOW_AUTO_REFUSE_1");
         }
         else
         {
            this._auto_refuse.text = LangUtil.get("ACCEPTPRENTICE_OR_TEACHER_WINDOW_AUTO_REFUSE_2");
         }
         this._auto_refuse.upTextColor = 65280;
         addChild(this._auto_refuse);
         this._jingyanValue.htmlText = CN.replaceString(LangUtil.get("ACCEPT_PRENTICE_OR_TEACHER_WINDOW_TEXT_1"),0);
         this._shengwangValue.htmlText = CN.replaceString(LangUtil.get("ACCEPT_PRENTICE_OR_TEACHER_WINDOW_TEXT_2"),0);
         this.dolayout();
      }
      
      private function newBtn() : void
      {
         this._awardBtn_1 = new MButtonF();
         this._awardBtn_1.isScale9Grid = false;
         this._awardBtn_1.width = UIConfig.btn_width_four;
         this._awardBtn_1.text = LangUtil.get("LINGQU_JINGYAN_JIANGLI");
         this._awardBtn_1.addEventListener(MouseEvent.CLICK,this.onClickAwardBtn1,false,0,true);
         addChild(this._awardBtn_1);
         this._awardBtn_2 = new MButtonF();
         this._awardBtn_2.isScale9Grid = false;
         this._awardBtn_2.width = UIConfig.btn_width_four;
         this._awardBtn_2.text = LangUtil.get("LINGQU_SHENGWANG");
         this._awardBtn_2.visible = this._type == TEACHER_TYPE ? false : true;
         this._awardBtn_2.addEventListener(MouseEvent.CLICK,this.onClickAwardBtn2,false,0,true);
         addChild(this._awardBtn_2);
         this._reputeShopBtn = new MButtonF();
         this._reputeShopBtn.isScale9Grid = false;
         this._reputeShopBtn.width = UIConfig.btn_width_four;
         this._reputeShopBtn.text = LangUtil.get("REPUTE_SHOP_WINDOW_TITLE");
         this._reputeShopBtn.addEventListener(MouseEvent.CLICK,this.onClickReputeShopBtn,false,0,true);
         addChild(this._reputeShopBtn);
         this._shituBtn = new MButtonF();
         this._shituBtn.isScale9Grid = false;
         this._shituBtn.width = UIConfig.btn_width_two;
         if(this._type == PRENTICE_TYPE)
         {
            this._shituBtn.text = LangUtil.get("BAISHI_TEXT");
         }
         else
         {
            this._shituBtn.text = LangUtil.get("SHOUTU_TEXT");
         }
         this._shituBtn.addEventListener(MouseEvent.CLICK,this.onClickShituBtn,false,0,true);
         addChild(this._shituBtn);
      }
      
      private function onClickAwardBtn2(param1:MouseEvent) : void
      {
         if(this._type == PRENTICE_TYPE)
         {
            API.client.Tutor_requestFetchFame();
         }
      }
      
      private function newBackground() : void
      {
         this._background2 = new MYellow_background();
         addChild(this._background2);
         this._background3 = new MPane_background();
         addChild(this._background3);
      }
      
      private function onClickRefuseCheckBox(param1:MouseEvent) : void
      {
         if(this._auto_refuse.selected)
         {
            this._auto_accept.selected = !this._auto_refuse.selected;
         }
         if(this._type == PRENTICE_TYPE)
         {
            ShituListManage.AUTO_REFUSE_TEACHER = this._auto_refuse.selected == true ? 3 : 2;
            ShituListManage.AUTO_ACCEPT_TEACHER = 0;
         }
         else
         {
            ShituListManage.AUTO_REFUSE_PRENTICE = this._auto_refuse.selected == true ? 3 : 2;
            ShituListManage.AUTO_ACCEPT_PRENTICE = 0;
         }
      }
      
      private function onClickAwardBtn1(param1:MouseEvent) : void
      {
         if(this._type == PRENTICE_TYPE)
         {
            API.client.Tutor_requestFetchExp();
         }
         else
         {
            API.ui.content.showTakePrizeWindow();
         }
      }
      
      private function onClickReputeShopBtn(param1:MouseEvent) : void
      {
         API.ui.content.showReputeShopWindow();
      }
      
      private function dolayout() : void
      {
         this._background2.x = 6;
         this._background2.y = 39;
         this._background2.width = background.width - 12;
         this._background2.height = background.height - 71;
         this._equipPane.x = 11;
         this._equipPane.y = this._background2.y + 5;
         this._onlineTmie.x = this._equipPane.x;
         this._onlineTmie.y = this._equipPane.y + 250 + 4;
         this._background3.width = 316;
         this._background3.height = 250;
         this._background3.x = this._equipPane.x + this._equipPane.width;
         this._background3.y = this._equipPane.y;
         this._listPanel.x = this._background3.x;
         this._listPanel.y = this._background3.y;
         this._say.x = this._background3.x;
         this._say.y = this._background3.y + this._background3.height + 5;
         this._jingyanValue.x = this._say.x;
         this._jingyanValue.y = this._say.y + this._say.textHeight + 8;
         this._shengwangValue.x = this._say.x;
         this._shengwangValue.y = this._jingyanValue.y + this._jingyanValue.textHeight + 8;
         this._reputeShopBtn.x = this._background3.x + this._background3.width - this._reputeShopBtn.width - 5;
         --this._shengwangValue.y;
         this._awardBtn_2.x = this._reputeShopBtn.x - this._awardBtn_2.width - 3;
         this._awardBtn_2.y = this._reputeShopBtn.y;
         this._awardBtn_1.x = this._reputeShopBtn.x;
         this._awardBtn_1.y = this._reputeShopBtn.y - this._awardBtn_1.height - 2;
         this._shituBtn.x = this._background2.x + (this._background2.width - this._shituBtn.width) / 2;
         this._shituBtn.y = this._background2.y + this._background2.height + 5;
         this._auto_accept.x = this._background2.x;
         this._auto_accept.y = this._shituBtn.y;
         this._auto_refuse.x = this._shituBtn.x + this._shituBtn.width + (this._background2.width - 2 * this._auto_refuse.width - this._shituBtn.width) / 2;
         this._auto_refuse.y = this._auto_accept.y;
      }
      
      public function setEquipPane(param1:CharacterFullInfo, param2:CharXieOnlineInfo) : void
      {
         this._equipPane.setData(ItemFactory.createInitEqpedItems(param1.equippedItems));
         this._equipPane.setOtherImgChar(param1.face);
         this._equipPane.setShenqiData(ItemFactory.createInitShenQitems(param1.shenqiItems));
         this._equipPane.setHunjieData(ItemFactory.createInitHunjietems(param1.ringItems));
         this._equipPane.setLingQiData(ItemFactory.createInitLingQiItems(param1.lingQiItems));
         this.setDataOnlineTmie(param1,param2);
      }
      
      private function onClickShituBtn(param1:MouseEvent) : void
      {
         if(this._type == PRENTICE_TYPE)
         {
            API.client.Tutor_requestApplyTutor(this._listPanel.selectCharId);
         }
         else
         {
            API.client.Tutor_requestApplyStudent(this._listPanel.selectCharId);
         }
      }
      
      public function setCheckBoxSelected(param1:Object) : void
      {
         if(this._type == PRENTICE_TYPE)
         {
            this._auto_accept.selected = ShituListManage.AUTO_ACCEPT_TEACHER == 1 ? true : false;
            this._auto_refuse.selected = ShituListManage.AUTO_REFUSE_TEACHER == 3 ? true : false;
         }
         else
         {
            this._auto_accept.selected = ShituListManage.AUTO_ACCEPT_PRENTICE == 1 ? true : false;
            this._auto_refuse.selected = ShituListManage.AUTO_REFUSE_PRENTICE == 3 ? true : false;
         }
         this._jingyanValue.htmlText = CN.replaceString(LangUtil.get("ACCEPT_PRENTICE_OR_TEACHER_WINDOW_TEXT_1"),param1.myExp);
         this._shengwangValue.htmlText = CN.replaceString(LangUtil.get("ACCEPT_PRENTICE_OR_TEACHER_WINDOW_TEXT_2"),param1.myFame);
      }
      
      private function onClickCheckBox(param1:MouseEvent) : void
      {
         if(this._auto_accept.selected)
         {
            this._auto_refuse.selected = !this._auto_accept.selected;
         }
         if(this._type == PRENTICE_TYPE)
         {
            ShituListManage.AUTO_ACCEPT_TEACHER = this._auto_accept.selected == true ? 1 : 0;
            ShituListManage.AUTO_REFUSE_TEACHER = 2;
         }
         else
         {
            ShituListManage.AUTO_ACCEPT_PRENTICE = this._auto_accept.selected == true ? 1 : 0;
            ShituListManage.AUTO_REFUSE_PRENTICE = 2;
         }
      }
      
      private function setShengWangAndJingyanValue() : void
      {
         if(ShituListManage.getIntance().expAndFameData)
         {
            this._jingyanValue.htmlText = CN.replaceString(LangUtil.get("ACCEPT_PRENTICE_OR_TEACHER_WINDOW_TEXT_1"),ShituListManage.getIntance().expAndFameData.myExp);
            this._shengwangValue.htmlText = CN.replaceString(LangUtil.get("ACCEPT_PRENTICE_OR_TEACHER_WINDOW_TEXT_2"),ShituListManage.getIntance().expAndFameData.myFame);
         }
      }
   }
}

