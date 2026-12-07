package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.game.world.handlers.SkillHandler;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.roles.numericalValue.FightValue;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.skill.SkillCell;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class ShouLiJianPanel extends MUIComponent
   {
      
      private var _master:int;
      
      private var _checkBox:MCheckBox;
      
      private var _attackAbiltyItem:FormItem2;
      
      private var _shouLiJianPath:Object;
      
      private var _level:int;
      
      private var _gainItem:FormItem2;
      
      private var _skillBox:Sprite;
      
      private var _attackCountItem:FormItem2;
      
      private var _nameItem:FormItem2;
      
      private var _pingJiItem:FormItem2;
      
      private var _tuPoBtn:MButton3;
      
      public var shouLiJianTriger:int;
      
      private var _teShuTitle:MLabel;
      
      private var _attackDistanceItem:FormItem2;
      
      private var _levelItem:MLabel;
      
      private var _ratioItem:FormItem2;
      
      private var _shouLiJian:ByteArrayImage;
      
      private var _triggle:int;
      
      private var _teShuField:TextArea2;
      
      private var _textField:TextArea2;
      
      private var _progressItem:FormItem2;
      
      private var _isMyShouLiJian:Boolean;
      
      private var _detailInfoSkin:DisplayObject;
      
      private var _levelBar:MBar;
      
      private var _pageButtons2:PageComponent;
      
      private var _shouLiJianSkin:DisplayObject;
      
      private var _isStageChanged:Boolean = false;
      
      private var _currentItem1:FormItem2;
      
      private var _currentItem2:FormItem2;
      
      private var _currentItem3:FormItem2;
      
      private var _currentItem4:FormItem2;
      
      public var otherAtk:int;
      
      private var _speedBtn:MButton3;
      
      private var _isInit:Boolean = false;
      
      private var _stage:int = -1;
      
      public function ShouLiJianPanel()
      {
         super();
      }
      
      public function updateView(param1:int, param2:int, param3:int, param4:Boolean) : void
      {
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         if(this._stage != param1)
         {
            this._isStageChanged = true;
         }
         this._stage = param1;
         this._level = param2;
         this._master = param3;
         this._checkBox.selected = param4;
         var _loc5_:Object = JingMaiSource.getInstance().getShouLiJianConfigure(param1);
         if(_loc5_)
         {
            this._tuPoBtn.enabled = this._speedBtn.enabled = true;
            this._currentItem1.contentText = _loc5_.name;
            _loc6_ = JingMaiSource.getInstance().getShouLiJianLevel(param1,param2);
            _loc7_ = _loc5_.levels[_loc6_];
            if(_loc7_)
            {
               this._currentItem2.contentText = param3 + "/" + _loc7_.master_max;
               this._triggle = _loc7_.triggle_rate;
               this.updateTriggle();
            }
            else
            {
               this._currentItem2.contentText = param3 + "/?";
               this._currentItem4.contentText = "?%";
            }
            this._currentItem3.contentText = param2 + "/" + JingMaiSource.getInstance().getMaxShouLiJianLevel(param1) + LangUtil.get("QUEST_ITEMHAND_PETCELL");
            this._checkBox.enabled = this._isMyShouLiJian;
         }
         else
         {
            this._currentItem1.contentText = " ";
            this._currentItem2.contentText = " ";
            this._currentItem3.contentText = " ";
            this._currentItem4.contentText = " ";
            this._checkBox.enabled = false;
            this._tuPoBtn.enabled = this._speedBtn.enabled = false;
         }
         if(this._pageButtons2.currentPage == param1 || !this._isInit)
         {
            this._isInit = true;
            this.updateStageView(param1);
         }
         else if(this._isStageChanged)
         {
            this._isStageChanged = false;
            this.updateStageView(this._pageButtons2.currentPage);
         }
      }
      
      private function page1ChangedHanlder(param1:PageEvent) : void
      {
         this.updateStageView(param1.currentPage);
      }
      
      public function updateTriggle() : void
      {
         var _loc1_:String = this._triggle + "";
         var _loc2_:int = this._isMyShouLiJian ? SkillHandler.getInstance().addedSLJRate : this.shouLiJianTriger;
         if(_loc2_ > 0)
         {
            _loc1_ += "<font color=\'#00ff00\'>+" + _loc2_ + "</font>";
         }
         this._currentItem4.contentText = "<font color=\'#ffffff\'>" + _loc1_ + "%</font>";
      }
      
      public function hideShouLiJian() : void
      {
         this.destroyShouLiJian();
      }
      
      private function clickCheckBoxHandler(param1:MouseEvent) : void
      {
         if(this._isMyShouLiJian)
         {
            if(KuaFuManager.getInstance().inKuaFuBattle())
            {
               return;
            }
            API.client.requestAnQi_SetOpenStatus(this._checkBox.selected);
         }
      }
      
      public function showShouLiJIan() : void
      {
         this._isInit = false;
         this.updateView(this._stage,this._level,this._master,JingMaiSource.getInstance().isOpenShouLiJian);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:TextFormat = null;
         setSize(421,367);
         setSkin(MPane_background);
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.leading = 4;
         this._textField.setSize(190,145);
         this._textField.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         addChild(this._textField);
         this._textField.htmlText = CN.SHOULIJIAN_PANEL_SAY;
         this._currentItem1 = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_CURRENT_USE_JIAN,[16748800,65280],[122,80]);
         this._currentItem1.x = this._textField.x + this._textField.width + 15;
         this._currentItem1.y = this._textField.y;
         addChild(this._currentItem1);
         this._currentItem2 = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_CURRENT_XIULIAN_JINDU,[16748800,16777215],[122,80]);
         this._currentItem2.x = this._currentItem1.x;
         this._currentItem2.y = this._currentItem1.y + this._currentItem1.height + 4;
         addChild(this._currentItem2);
         this._currentItem3 = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_CURRENT_XIULIAN_LEVEL,[16748800,16777215],[122,80]);
         this._currentItem3.x = this._currentItem1.x;
         this._currentItem3.y = this._currentItem2.y + this._currentItem2.height + 4;
         addChild(this._currentItem3);
         this._currentItem4 = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_CURRENT_CHUFA_JILV,[16748800,16777215],[122,80]);
         this._currentItem4.x = this._currentItem1.x;
         this._currentItem4.y = this._currentItem3.y + this._currentItem3.height + 4;
         addChild(this._currentItem4);
         this._checkBox = new MCheckBoxF();
         this._checkBox.x = this._currentItem1.x + 30;
         this._checkBox.y = this._currentItem4.y + this._currentItem4.height + 27;
         this._checkBox.text = CN.SHOULIJIAN_PANEL_KAIQI_SHIYONG_JIAN;
         addChild(this._checkBox);
         this._checkBox.addEventListener(MouseEvent.CLICK,this.clickCheckBoxHandler);
         this._detailInfoSkin = new MPane_background();
         this._detailInfoSkin.x = this._textField.x;
         this._detailInfoSkin.y = this._textField.y + this._textField.height;
         addChild(this._detailInfoSkin);
         this._shouLiJianSkin = new UISwfMovieClipAgent("UISwf_ShouLiJian_ShouLiJianCellSkin",true).mcIgnoreLoading;
         this._shouLiJianSkin.x = this._detailInfoSkin.x + UIConfig.BORDER_GAP;
         this._shouLiJianSkin.y = this._detailInfoSkin.y + 30;
         addChild(this._shouLiJianSkin);
         this._pageButtons2 = new PageComponent(0);
         this._pageButtons2.x = this._shouLiJianSkin.x + (122 - this._pageButtons2.width) / 2;
         this._pageButtons2.y = this._shouLiJianSkin.y + 122 + 10;
         this._pageButtons2.firstAndLastBtnVisible = false;
         addChild(this._pageButtons2);
         this._pageButtons2.addEventListener(PageEvent.SET_PAGE,this.page2ChangedHanlder,false,0,true);
         this._nameItem = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_JIAN_NAME,[16565145,16777215],[74,79]);
         this._nameItem.x = this._shouLiJianSkin.x + 122 + 10;
         this._nameItem.y = this._detailInfoSkin.y + UIConfig.BORDER_GAP;
         addChild(this._nameItem);
         this._pingJiItem = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_PIN_JIE,[16565145,16777215],[73,35]);
         this._pingJiItem.x = this._nameItem.x + this._nameItem.width;
         this._pingJiItem.y = this._nameItem.y;
         addChild(this._pingJiItem);
         _loc1_ = this._pingJiItem.titleLabel.textField.defaultTextFormat;
         _loc1_.letterSpacing = 3;
         this._progressItem = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_XIULIAN_JINADU,[16565145,16777215],[74,125]);
         this._progressItem.titleLabel.textFormat = _loc1_;
         this._progressItem.x = this._nameItem.x;
         this._progressItem.y = this._nameItem.y + this._nameItem.height + 3;
         addChild(this._progressItem);
         this._speedBtn = BaseUtil.getButton(CN.SHOULIJIAN_PANEL_TISHENG_SUDU,this.tiShengSuduHandler);
         this._speedBtn.isScale9Grid = false;
         this._speedBtn.width = UIConfig.btn_width_four;
         this._speedBtn.x = this._progressItem.x + this._progressItem.width + UIConfig.BORDER_GAP;
         this._speedBtn.y = this._progressItem.y;
         addChild(this._speedBtn);
         this._levelItem = BaseUtil.getLabel(CN.SHOULIJIAN_PANEL_XIULIAN_DENGJI);
         this._levelItem.adjustContent = false;
         this._levelItem.width = 74;
         this._levelItem.textFormat = _loc1_;
         this._levelItem.x = this._nameItem.x;
         this._levelItem.y = this._progressItem.y + this._progressItem.height + 3;
         addChild(this._levelItem);
         this._levelBar = new MBarExpF();
         this._levelBar.showTitle = false;
         this._levelBar.x = this._levelItem.x + this._levelItem.width - 42;
         this._levelBar.y = this._levelItem.y + 2;
         this._levelBar.width = 125;
         addChild(this._levelBar);
         this._tuPoBtn = BaseUtil.getButton(CN.JINGMAI_PANE1_TUPO_PINGJING,this.tuPoHandler);
         this._tuPoBtn.isScale9Grid = false;
         this._tuPoBtn.width = UIConfig.btn_width_four;
         this._tuPoBtn.x = this._speedBtn.x;
         this._tuPoBtn.y = this._levelItem.y + 2;
         addChild(this._tuPoBtn);
         this._gainItem = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_HUODE_FANGSHI,[16565145,16777215],[74,185],false);
         this._gainItem.titleLabel.textFormat = _loc1_;
         this._gainItem.x = this._nameItem.x;
         this._gainItem.y = this._levelItem.y + this._levelItem.height + 2;
         addChild(this._gainItem);
         this._attackAbiltyItem = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_GONGJI_NENGLI,[16565145,16777215],[74,185],false);
         this._attackAbiltyItem.titleLabel.textFormat = _loc1_;
         this._attackAbiltyItem.x = this._nameItem.x;
         this._attackAbiltyItem.y = this._gainItem.y + this._gainItem.height;
         addChild(this._attackAbiltyItem);
         this._attackDistanceItem = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_ATTACK_DISTANCE,[16565145,16777215],[74,185],false);
         this._attackDistanceItem.titleLabel.textFormat = _loc1_;
         this._attackDistanceItem.x = this._nameItem.x;
         this._attackDistanceItem.y = this._attackAbiltyItem.y + this._attackAbiltyItem.height;
         addChild(this._attackDistanceItem);
         this._attackCountItem = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_ATTACK_COUNT,[16565145,16777215],[88,80],false);
         this._attackCountItem.x = this._nameItem.x + 122;
         this._attackCountItem.y = this._attackDistanceItem.y + 14;
         addChild(this._attackCountItem);
         this._ratioItem = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_RATIO,[16565145,16777215],[74,60],false);
         this._ratioItem.titleLabel.textFormat = _loc1_;
         this._ratioItem.x = this._nameItem.x;
         this._ratioItem.y = this._attackDistanceItem.y + this._attackDistanceItem.height;
         addChild(this._ratioItem);
         this._teShuTitle = BaseUtil.getLabel(CN.SHOULIJIAN_PANEL_TESHU_NEGNLI,16565145);
         this._teShuTitle.textFormat = _loc1_;
         this._teShuTitle.x = this._nameItem.x;
         this._teShuTitle.y = this._ratioItem.y + this._ratioItem.height;
         addChild(this._teShuTitle);
         this._teShuField = new TextArea2();
         this._teShuField.hasGlow = true;
         this._teShuField.x = this._teShuTitle.x + this._teShuTitle.width + 12;
         this._teShuField.y = this._teShuTitle.y + 2;
         this._teShuField.setSize(195,60);
         this._teShuField.htmlText = CN.SHOULIJIAN_PANEL_TESHU_SAY;
         addChild(this._teShuField);
         this.initView();
      }
      
      private function createShouLiJian() : void
      {
         if(this._shouLiJianPath)
         {
            if(!this._shouLiJian)
            {
               this._shouLiJian = new ByteArrayImage();
               this._shouLiJian.x = this._shouLiJianSkin.x + 5;
               this._shouLiJian.y = this._shouLiJianSkin.y + 5;
            }
            this._shouLiJian.data = this._shouLiJianPath.value;
            addChild(this._shouLiJian);
         }
      }
      
      private function page2ChangedHanlder(param1:PageEvent) : void
      {
         this.updateStageView(param1.currentPage);
      }
      
      private function destroyShouLiJian() : void
      {
         if(Boolean(this._shouLiJian) && Boolean(this._shouLiJian.parent))
         {
            removeChild(this._shouLiJian);
         }
      }
      
      private function tiShengSuduHandler(param1:MouseEvent) : void
      {
         var _loc2_:ShouLiJianTiShengWindow = null;
         if(this._isMyShouLiJian)
         {
            if(KuaFuManager.getInstance().inKuaFuBattle())
            {
               return;
            }
            API.ui.content.setDOShow(UIConfig.SHOU_LI_JIAN_TI_SHENG_WINDOW,true);
            _loc2_ = API.ui.content.windowMap[UIConfig.SHOU_LI_JIAN_TI_SHENG_WINDOW];
            if(_loc2_)
            {
               _loc2_.updateView(this._stage,this._level,this._master);
            }
         }
      }
      
      private function initView() : void
      {
         this._pageButtons2.reset(8,1);
      }
      
      private function tuPoHandler(param1:MouseEvent) : void
      {
         var _loc2_:ThroughShouLiJianWindow = null;
         if(this._isMyShouLiJian)
         {
            if(KuaFuManager.getInstance().inKuaFuBattle())
            {
               return;
            }
            API.ui.content.setDOShow(UIConfig.THROUGH_SHOU_LI_JIAN_WINDOW,true);
            _loc2_ = API.ui.content.windowMap[UIConfig.THROUGH_SHOU_LI_JIAN_WINDOW];
            if(_loc2_)
            {
               _loc2_.updateView(this._stage,this._level,this._master);
            }
         }
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         if(this._detailInfoSkin)
         {
            this._detailInfoSkin.width = _width - UIConfig.BORDER_GAP * 2;
            this._detailInfoSkin.height = _height - this._textField.y - this._textField.height - UIConfig.BORDER_GAP;
         }
      }
      
      private function updateStageView(param1:int) : void
      {
         CallaterManager.callater(this.updateStageViewNow,param1);
      }
      
      public function set isMyShouLiJian(param1:Boolean) : void
      {
         this._isMyShouLiJian = param1;
         if(!this._isMyShouLiJian)
         {
            this._checkBox.enabled = false;
         }
      }
      
      private function updateStageViewNow(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Array = null;
         var _loc10_:int = 0;
         var _loc11_:Object = null;
         var _loc12_:int = 0;
         var _loc13_:SkillCell = null;
         var _loc14_:SkillInfo = null;
         var _loc15_:Object = null;
         if(param1 == 0)
         {
            param1 = 1;
         }
         this._pageButtons2.currentPage = param1;
         if(param1 == this._stage)
         {
            this._speedBtn.text = CN.SHOULIJIAN_PANEL_TISHENG_SUDU;
            this._tuPoBtn.text = CN.JINGMAI_PANE1_TUPO_PINGJING;
            this._speedBtn.enabled = true;
         }
         else if(param1 < this._stage)
         {
            this._speedBtn.text = CN.SHOULIJIAN_PANEL_YIXIULIAN;
            this._tuPoBtn.text = CN.SHOULIJIAN_PANEL_YIXIULIAN;
            this._speedBtn.enabled = false;
         }
         else
         {
            this._speedBtn.text = CN.SHOULIJIAN_PANEL_WEIXIULIAN;
            this._tuPoBtn.text = CN.SHOULIJIAN_PANEL_WEIXIULIAN;
            this._speedBtn.enabled = false;
         }
         var _loc2_:Object = JingMaiSource.getInstance().getShouLiJianConfigure(param1);
         if(_loc2_)
         {
            if(param1 == this._stage)
            {
               _loc3_ = this._level;
               this._levelBar.setData(_loc3_,JingMaiSource.getInstance().getMaxShouLiJianLevel(param1));
               if(JingMaiSource.getInstance().isFull(JingMaiSource.getInstance().getShouLiJianLevel(param1,_loc3_),param1))
               {
                  this._levelBar.tf.text = CN.SHOULIJIAN_YI_DA_PING_JIN;
               }
            }
            else if(param1 < this._stage)
            {
               _loc3_ = JingMaiSource.getInstance().getMaxShouLiJianLevel(param1);
               this._levelBar.setData(100,100);
               this._levelBar.tf.text = CN.SHOULIJIAN_YI_DA_PING_JIN;
            }
            else
            {
               _loc3_ = JingMaiSource.getInstance().getMaxShouLiJianLevel(param1 - 1) + 1;
               this._levelBar.setData(0,0);
            }
            _loc4_ = JingMaiSource.getInstance().getShouLiJianLevel(param1,_loc3_);
            _loc5_ = _loc2_.levels[_loc4_];
            this._nameItem.contentText = _loc2_.name;
            this._pingJiItem.contentText = param1 + CN.SHOULIJIAN_PANEL_JIE;
            this._gainItem.contentText = CN.replaceString(CN.SHOULIJIAN_PANEL_GAIN,JingMaiSource.SHOU_LI_JIAN_LIMIT_LEVEL);
            if(_loc5_)
            {
               _loc7_ = param1 == this._stage ? this._master : (param1 > this._stage ? 0 : int(_loc5_.master_max));
               this._progressItem.contentText = _loc7_ + "/" + _loc5_.master_max;
               _loc8_ = this._isMyShouLiJian ? int(FightValue.atk) : this.otherAtk;
               this._attackAbiltyItem.contentText = int(_loc8_ * _loc5_.atk_rate / 100) + "(" + _loc5_.atk_rate + "%" + CN.SHOULIJIAN_PANEL_ATTACK_ABILTY + ")";
               this._ratioItem.contentText = _loc5_.triggle_rate + "%";
            }
            this._shouLiJianPath = JingMaiSource.getInstance().getShouLiJianSkin(param1,_loc3_);
            this.destroyShouLiJian();
            this.createShouLiJian();
            _loc6_ = _loc2_.attack;
            if(_loc6_)
            {
               this._attackDistanceItem.contentText = int(_loc6_.range / 10) + CN.SHOULIJIAN_PANEL_GE;
               this._attackCountItem.contentText = _loc6_.target + "";
               _loc9_ = [];
               if(_loc6_.skills)
               {
                  for each(_loc11_ in _loc6_.skills)
                  {
                     _loc9_.push(_loc11_);
                  }
               }
               _loc10_ = int(_loc9_.length);
               if(_loc10_ > 0)
               {
                  this._teShuField.visible = false;
                  if(!this._skillBox)
                  {
                     this._skillBox = new Sprite();
                     this._skillBox.x = this._teShuField.x;
                     this._skillBox.y = this._teShuField.y;
                     addChild(this._skillBox);
                  }
                  this._skillBox.visible = true;
                  while(this._skillBox.numChildren > 0)
                  {
                     this._skillBox.removeChildAt(0);
                  }
                  _loc12_ = 0;
                  while(_loc12_ < _loc10_)
                  {
                     _loc13_ = new SkillCellF();
                     _loc14_ = new SkillInfo();
                     _loc14_.id = _loc9_[_loc12_];
                     _loc15_ = API.dataCenter.createSkillObject(_loc14_);
                     _loc15_["coolTime"] = SkillDataTool.getSkillCooltime(0,1);
                     _loc15_["isShouLiJianSkill"] = true;
                     _loc13_.setCellValue(_loc15_);
                     _loc13_.setSkillIcon();
                     _loc13_.floorText.text = " ";
                     _loc13_.x = _loc12_ * _loc13_.width;
                     this._skillBox.addChild(_loc13_);
                     _loc12_++;
                  }
               }
               else
               {
                  if(this._skillBox)
                  {
                     this._skillBox.visible = false;
                  }
                  this._teShuField.visible = true;
               }
            }
         }
      }
   }
}

