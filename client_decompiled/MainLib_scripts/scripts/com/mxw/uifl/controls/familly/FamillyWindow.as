package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.famillyshop.FamillyShopManager;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.display.Shape;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextFieldType;
   
   public class FamillyWindow extends UIWindow
   {
      
      private static const LABEL_STRINGS:Array = [CN.FAMILLY__WINDOW_CHATNAME,CN.CHARACTOR_LEVEL,CN.FAMILLY_GONGXIAN_WINDOW_ZHIWU,CN.FAMILLY_GONGXIAN_WINDOW_GONGXIAN,CN.FAMILLY_GONGXIAN_WINDOW_CAIFU];
      
      private var _list:List;
      
      private var _infoTextArea:TextArea2;
      
      private var _famillyFlagBtn:MButton3;
      
      private var _famillyData:Object;
      
      private var _chengYuanBtn:MButton3;
      
      private var _listBtn:MButton3;
      
      private var _infoBoxSkin:LeafBorder;
      
      private var _jiaHuiTip:MToolTip;
      
      private var _skillBtn:MButton3;
      
      private var _sortBoxSkin:LeafBorder;
      
      private var _gongGaoTextArea:TextArea2;
      
      private var _jiaHuiCell:SimpleItemCell;
      
      private var _jiaHuiBgShape:Shape;
      
      private var _modifyBtn:MButton3;
      
      private var _jiaChengLabel:MGlowLabel;
      
      private var _famillyShopBtn:MButton3;
      
      private var _nameForm:FormItem2;
      
      private var _famillyPetBtn:MButton3;
      
      private var _levelValueLabel:MGlowLabel;
      
      private var _jiaHuiBoxSkin:DisplayObject;
      
      private var _shengjiBtn:MButton3;
      
      private var _isMyFamilly:Boolean;
      
      private var _levelLabel:MGlowLabel;
      
      private var _gongGaoBoxSkin:LeafBorder;
      
      private var _gongXianBtn:MButton3;
      
      public function FamillyWindow()
      {
         super(617,390,true);
      }
      
      private function createTextArea(param1:Number, param2:Number, param3:String, param4:uint = 16777215) : TextArea2
      {
         var _loc5_:TextArea2 = new TextArea2(param4);
         _loc5_.setPosition(param1,param2);
         _loc5_.paddingBottom = _loc5_.paddingTop = _loc5_.paddingLeft = _loc5_.paddingRight = 10;
         _loc5_.hasGlow = true;
         _loc5_.htmlText = param3;
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function updateJiaHuiView() : void
      {
         if(this._jiaHuiTip)
         {
            this._jiaHuiTip.removeTip();
         }
         this._jiaHuiCell.setIcon(PicTool.getJiaHuiPic(this._famillyData.flag.style));
         this.drawJiaHuiBackground(this._jiaHuiCell,this._famillyData.flag.level);
         this._jiaHuiTip = MToolTipText.createToolTip(stage,this._jiaHuiCell,FamillyManager.getInstance().getJiaHuiJiaChengString(this._famillyData.flag.level));
         this._nameForm.contentText = this._famillyData.flag.name;
         this._levelValueLabel.text = this._famillyData.flag.level + CN.COMMON_JI;
         this._infoTextArea.text = this.getDetailInfoStr();
      }
      
      private function drawJiaHuiBackground(param1:SimpleItemCell, param2:int) : void
      {
         var _loc3_:uint = this.getJiaHuiLevelColor(param2);
         if(this._jiaHuiBgShape && Boolean(this._jiaHuiBgShape.parent))
         {
            this._jiaHuiBgShape.parent.removeChild(this._jiaHuiBgShape);
         }
         this._jiaHuiBgShape = new Shape();
         this._jiaHuiBgShape.graphics.clear();
         this._jiaHuiBgShape.graphics.beginFill(_loc3_);
         this._jiaHuiBgShape.graphics.drawRect(0,0,param1.width,param1.height);
         this._jiaHuiBgShape.graphics.endFill();
         param1.addChildAt(this._jiaHuiBgShape,0);
      }
      
      private function getJiaHuiLevelColor(param1:int) : uint
      {
         switch(param1)
         {
            case 1:
               return 16777215;
            case 2:
               return 65280;
            case 3:
               return 2003199;
            case 4:
               return 12190201;
            default:
               return 16766720;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         ProgressView.hideProgress(this);
      }
      
      private function modifyGongGaoHandler(param1:MouseEvent) : void
      {
         if(this._gongGaoTextArea.text)
         {
            API.client.requestBanghuiChangeNotice(this._gongGaoTextArea.text);
         }
      }
      
      private function showFamillyShopHandler(param1:MouseEvent) : void
      {
         FamillyShopManager.getInstance().openFamillyShopWindow();
      }
      
      override protected function createChildren() : void
      {
         var _loc3_:DisplayObject = null;
         var _loc4_:Number = Number(NaN);
         super.createChildren();
         title = CN.FAMILLY__WINDOW_TITLE;
         this._jiaHuiBoxSkin = new MPane_background();
         this._jiaHuiBoxSkin.width = 210;
         this._jiaHuiBoxSkin.height = 142;
         this._jiaHuiBoxSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._jiaHuiBoxSkin.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(this._jiaHuiBoxSkin);
         this._gongGaoBoxSkin = this.createLeafBorder(380,127,this._jiaHuiBoxSkin.x + this._jiaHuiBoxSkin.width + 1,this._jiaHuiBoxSkin.y + 14);
         this._infoBoxSkin = this.createLeafBorder(210,149,this._jiaHuiBoxSkin.x,this._jiaHuiBoxSkin.y + this._jiaHuiBoxSkin.height + 20);
         this._sortBoxSkin = this.createLeafBorder(380,149,this._infoBoxSkin.x + this._infoBoxSkin.width + 1,this._infoBoxSkin.y);
         this._gongGaoBoxSkin.labelText = LangUtilUI.get("UI_30");
         this._infoBoxSkin.labelText = LangUtilUI.get("UI_31");
         this._sortBoxSkin.labelText = LangUtilUI.get("UI_9");
         this._nameForm = new FormItem2(false);
         this._nameForm.setTitleAndContentSize(64,135);
         this._nameForm.titleColor = 16777215;
         this._nameForm.contentColor = UIConfig.UI_GREEN;
         this._nameForm.title = CN.FAMILLY__WINDOW_JIAHUI_NAME;
         this._nameForm.x = this._jiaHuiBoxSkin.x + UIConfig.CONTENT_GAP;
         this._nameForm.y = this._jiaHuiBoxSkin.y + UIConfig.CONTENT_GAP;
         addChild(this._nameForm);
         this._levelLabel = this.createLabel(this._nameForm.x,this._nameForm.y + 22,CN.FAMILLY__WINDOW_JIAHUI_LEVEL);
         this._levelValueLabel = this.createLabel(this._levelLabel.x + 60,this._levelLabel.y,"1" + CN.COMMON_JI);
         this._jiaChengLabel = this.createLabel(this._nameForm.x,this._levelLabel.y + 22,CN.FAMILLY__WINDOW_JIACHENG_SHUXING);
         this._jiaHuiCell = new SimpleItemCell();
         this._jiaHuiCell.x = this._nameForm.x + 10;
         this._jiaHuiCell.y = this._jiaChengLabel.y + 24;
         addChild(this._jiaHuiCell);
         this._gongGaoTextArea = this.createTextArea(this._gongGaoBoxSkin.x,this._gongGaoBoxSkin.y," ");
         this._gongGaoTextArea.setSize(this._gongGaoBoxSkin.width,this._gongGaoBoxSkin.height + 10);
         this._gongGaoTextArea.type = TextFieldType.INPUT;
         this._gongGaoTextArea.textField.maxChars = 200;
         this._modifyBtn = this.createButton(this._gongGaoBoxSkin.x + this._gongGaoBoxSkin.width - 42,this._gongGaoBoxSkin.y + this._gongGaoBoxSkin.height - 28,LangUtil.get("STALL_MODIFY_BUTTON_NAME"),this.modifyGongGaoHandler);
         this._modifyBtn.width = UIConfig.btn_width_two;
         this._infoTextArea = this.createTextArea(this._infoBoxSkin.x,this._infoBoxSkin.y," ",UIConfig.UI_ORANGE);
         this._infoTextArea.setSize(this._infoBoxSkin.width,this._infoBoxSkin.height);
         this._list = new List();
         this._list.rowHeight = 23;
         this._list.x = this._sortBoxSkin.x + UIConfig.CONTENT_GAP;
         this._list.y = this._sortBoxSkin.y + 27;
         this._list.width = this._sortBoxSkin.width - UIConfig.CONTENT_GAP * 2;
         this._list.height = this._sortBoxSkin.height - UIConfig.CONTENT_GAP - 25;
         addChild(this._list);
         this._list.setStyle("cellRenderer",FamillyItemRenderer);
         var _loc1_:Point = new Point();
         _loc1_.x = this._list.x;
         _loc1_.y = this._sortBoxSkin.y + UIConfig.BORDER_GAP + 2;
         var _loc2_:Number = 110;
         this.createListLable(LABEL_STRINGS[0],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 58;
         this.createListLable(LABEL_STRINGS[1],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 64;
         this.createListLable(LABEL_STRINGS[2],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 68;
         this.createListLable(LABEL_STRINGS[3],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 68;
         this.createListLable(LABEL_STRINGS[4],_loc1_,_loc2_,false);
         _loc3_ = new LineHPicF();
         _loc3_.width = this._list.width;
         _loc3_.x = this._list.x;
         _loc3_.y = _loc1_.y + 18;
         addChild(_loc3_);
         _loc4_ = 16;
         this._listBtn = this.createButton(72,_height - 27,CN.FAMILLY_LIST_WINDOW_TITLE,this.showJiaZhuListHandler);
         this._listBtn.width = UIConfig.btn_width_four;
         this._listBtn.x = (_width - this._listBtn.width * 8 - _loc4_ * 7) / 2;
         this._shengjiBtn = this.createButton(this._listBtn.x + this._listBtn.width + _loc4_,this._listBtn.y,CN.FAMILLY__WINDOW_SHENGJI,this.jiaZhuShengjiHandler);
         this._shengjiBtn.width = UIConfig.btn_width_four;
         this._skillBtn = this.createButton(this._shengjiBtn.x + this._shengjiBtn.width + _loc4_,this._listBtn.y,CN.FAMILLY_SKILL_WINDOW,this.showSkillHandler);
         this._skillBtn.width = UIConfig.btn_width_four;
         this._skillBtn.enabled = false;
         this._famillyPetBtn = this.createButton(this._skillBtn.x + this._skillBtn.width + _loc4_,this._listBtn.y,CN.FAMILLY_WINDOW_JIAZU_WEISHOU,this.showFamillyPetHandler);
         this._famillyPetBtn.width = UIConfig.btn_width_four;
         this._famillyPetBtn.enabled = false;
         this._famillyFlagBtn = this.createButton(this._famillyPetBtn.x + this._famillyPetBtn.width + _loc4_,this._listBtn.y,CN.FAMILLY_FLAG_WINDOW_TITLE,this.showFamillyFlagHandler);
         this._famillyFlagBtn.width = UIConfig.btn_width_four;
         this._gongXianBtn = this.createButton(this._famillyFlagBtn.x + this._famillyFlagBtn.width + _loc4_,this._listBtn.y,CN.FAMILLY_GONGXIAN_WINDOW_TITLE,this.showGongXianHandler);
         this._gongXianBtn.width = UIConfig.btn_width_four;
         this._famillyShopBtn = this.createButton(this._gongXianBtn.x + this._gongXianBtn.width + _loc4_,this._listBtn.y,LangUtil.get("FAMILLYSHOP_TITLE"),this.showFamillyShopHandler);
         this._famillyShopBtn.visible = !SwitchController.FAMILLYSHOP_OFF;
         this._famillyShopBtn.width = UIConfig.btn_width_four;
         this._chengYuanBtn = this.createButton(this._famillyShopBtn.x + this._famillyShopBtn.width + _loc4_,this._listBtn.y,CN.FAMILLY_WINDOW_CHENGYUAN_INFO,this.showChengYuanHandler);
         this._chengYuanBtn.width = UIConfig.btn_width_four;
      }
      
      private function modifyNameHandler(param1:KeyboardEvent) : void
      {
         if(param1.keyCode != KeyCode.KEY_ENTER)
         {
            return;
         }
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_ZHONG_SE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y - 2);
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
      
      private function showFamillyFlagHandler(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showFamillyFlagView();
      }
      
      private function createLeafBorder(param1:Number, param2:Number, param3:Number, param4:Number) : LeafBorder
      {
         var _loc5_:LeafBorder = new LeafBorder(30);
         _loc5_.setSize(param1,param2);
         _loc5_.setPosition(param3,param4);
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function jiaZhuShengjiHandler(param1:MouseEvent) : void
      {
         var _loc2_:FamillyManager = FamillyManager.getInstance();
         if(_loc2_.getFamillyUpgradeCfg())
         {
            FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_UPGRADE_WINDOW);
         }
         else
         {
            API.ui.addNotice(CN.FAMILLY_WINDOW_JIAZU_LEVEL_MAX);
         }
      }
      
      private function showChengYuanHandler(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_MEMBERS_WINDOW);
      }
      
      public function updateJiaHui(param1:Object) : void
      {
         if(Boolean(this._famillyData) && this._isMyFamilly)
         {
            this._famillyData.flag = param1;
            this.updateJiaHuiView();
         }
      }
      
      private function createButton(param1:Number, param2:Number, param3:String, param4:Function) : MButton3
      {
         var _loc5_:MButton3 = new MButtonF();
         _loc5_.x = param1;
         _loc5_.y = param2;
         _loc5_.text = param3;
         addChild(_loc5_);
         _loc5_.addEventListener(MouseEvent.CLICK,param4,false,0,true);
         return _loc5_;
      }
      
      private function showFamillyPetHandler(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_PET_WINDOW);
      }
      
      private function createLabel(param1:Number, param2:Number, param3:String) : MGlowLabel
      {
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.color = 16777215;
         _loc4_.setPosition(param1,param2);
         _loc4_.text = param3;
         addChild(_loc4_);
         return _loc4_;
      }
      
      private function getDetailInfoStr() : String
      {
         var _loc1_:Date = new Date(this._famillyData.banghui.createTime);
         var _loc2_:String = "";
         _loc2_ += CN.FAMILLY_FLAG_WINDOW_NAME + this._famillyData.banghui.name + "\r";
         _loc2_ += CN.replaceString(CN.FAMILLY_WINDOW_FOUND_TIME,_loc1_.fullYear,_loc1_.month + 1,_loc1_.date) + "\r";
         _loc2_ += CN.FAMILLY_WINDOW_XIANREN_ZUZHANG + this._famillyData.banghui.leader + "\r";
         _loc2_ += CN.FAMILLY__WINDOW_JIAHUI_LEVEL + this._famillyData.flag.level + CN.COMMON_JI + "\r";
         _loc2_ += CN.FAMILLY_WINDOW_JIAZU_RENSHU + this._famillyData.banghui.memberCount + "\r";
         _loc2_ += CN.FAMILLY_WINDOW_LEVEL_ZONGHE + this._famillyData.banghui.levelSum + "\r";
         return _loc2_ + (CN.FAMILLY_WINDOW_BENZU_BOSS + this._famillyData.banghui.bossSum + "\r");
      }
      
      private function showSkillHandler(param1:MouseEvent) : void
      {
         API.ui.content.showSKILLWINDWOTab4();
      }
      
      public function initView() : void
      {
         ProgressView.showProgress(this);
         this._nameForm.contentText = " ";
         this._jiaHuiCell.itemData = null;
         this._levelValueLabel.text = " ";
         this._gongGaoTextArea.text = " ";
         this._infoTextArea.text = " ";
         this._list.dataProvider = new DataProvider([]);
      }
      
      private function showJiaZhuListHandler(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_LIST_WINDOW);
      }
      
      private function showGongXianHandler(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_GONG_XIAN_WINDOW);
      }
      
      public function setFaillyData(param1:Object, param2:Boolean) : void
      {
         ProgressView.hideProgress(this);
         this.updateFamilly(param2);
         if(param1)
         {
            this._famillyData = param1;
            if(parent)
            {
               this.updateJiaHuiView();
               this._gongGaoTextArea.text = this._famillyData.banghui.notice;
               this._list.dataProvider = new DataProvider(this._famillyData.members);
            }
         }
      }
      
      public function updateFamilly(param1:Boolean) : void
      {
         this._isMyFamilly = param1;
         this._famillyShopBtn.enabled = this._famillyFlagBtn.enabled = this._gongXianBtn.enabled = this._chengYuanBtn.enabled = this._famillyPetBtn.enabled = param1;
         if(FamillyManager.getInstance().famillyLevel < 2)
         {
            this._famillyShopBtn.enabled = false;
         }
         if(FamillyManager.getInstance().isManager && this._isMyFamilly)
         {
            this._shengjiBtn.enabled = this._modifyBtn.visible = true;
            this._gongGaoTextArea.textField.selectable = true;
         }
         else
         {
            this._shengjiBtn.enabled = this._modifyBtn.visible = false;
            this._gongGaoTextArea.textField.selectable = false;
         }
      }
   }
}

