package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.CommonListSkin;
   import com.mxw.uifl.controls.skill.SkillCell;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class PetInfoWindow extends UIWindow
   {
      
      private var _skillCells:Array = [];
      
      private var _fangyuLabel:MLabel;
      
      private var _nameForm:FormItem2;
      
      private var _equipPanel:PetEquipmentPanel;
      
      private var _gongjiBar:MBar;
      
      private var _chengZhangForm:FormItem2;
      
      private var _listSkin:CommonListSkin;
      
      private var _jiantiLabel:MLabel;
      
      private var _epLine:DisplayObject;
      
      private var _propLabels:Array = [];
      
      private var _line:DisplayObject;
      
      private var _fangyuBar:MBar;
      
      private var _qingshenBar:MBar;
      
      private var _levelForm:FormItem2;
      
      private var _wuXingForm:FormItem2;
      
      private var _priceForm:FormItem2;
      
      private var _epBar:MBar;
      
      private var _petData:PetAddValue;
      
      private var _gongjiLabel:MLabel;
      
      private var _expLabel:MLabel;
      
      private var _barLine:DisplayObject;
      
      private var _jiantiBar:MBar;
      
      private var _qingshenLabel:MLabel;
      
      public function PetInfoWindow()
      {
         super(424,412,false);
         title = CN.PETINFOWINDOW_TITLE;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this._equipPanel.destroy();
         super.onCloseBtnClick(param1);
      }
      
      override protected function createChildren() : void
      {
         var _loc4_:int = 0;
         var _loc5_:SkillCell = null;
         var _loc6_:PropLabel = null;
         super.createChildren();
         _contentBg = new MYellow_background();
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.y = 38;
         _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         _contentBg.x = UIConfig.CONTENT_GAP;
         addChild(_contentBg);
         this._equipPanel = new PetEquipmentPanel();
         this._equipPanel.setPosition(_contentBg.x + UIConfig.BORDER_GAP,_contentBg.y + UIConfig.BORDER_GAP);
         addChild(this._equipPanel);
         this._line = new LineHPicF();
         this._line.x = this._equipPanel.x + this._equipPanel.width + UIConfig.BORDER_GAP;
         this._line.y = this._equipPanel.y + this._equipPanel.height - 2;
         this._line.width = _contentBg.width - this._equipPanel.width - UIConfig.BORDER_GAP * 3;
         addChild(this._line);
         this._listSkin = new CommonListSkin();
         this._listSkin.setSize(174,202);
         this._listSkin.rowNum = 9;
         this._listSkin.setPosition(this._equipPanel.x,this._equipPanel.y + this._equipPanel.height + UIConfig.BORDER_GAP);
         addChild(this._listSkin);
         this._nameForm = new FormItem2(false);
         this._nameForm.titleColor = 16565145;
         this._nameForm.contentColor = 16777215;
         this._nameForm.setTitleAndContentSize(35,112);
         this._nameForm.x = this._line.x;
         this._nameForm.y = this._equipPanel.y;
         addChild(this._nameForm);
         this._nameForm.title = CN.insertBlankChar(CN.PETWINDOW_NAME,1,1);
         this._priceForm = new FormItem2(false);
         this._priceForm.titleColor = 16565145;
         this._priceForm.contentColor = 16777215;
         this._priceForm.setTitleAndContentSize(35,112);
         this._priceForm.x = this._nameForm.x;
         this._priceForm.y = this._nameForm.y + 20;
         addChild(this._priceForm);
         this._priceForm.title = CN.insertBlankChar(CN.PETWINDOW_PRICE,1,1);
         this._levelForm = new FormItem2(false);
         this._levelForm.titleColor = 16565145;
         this._levelForm.contentColor = 16777215;
         this._levelForm.setTitleAndContentSize(35,112);
         this._levelForm.x = this._nameForm.x;
         this._levelForm.y = this._priceForm.y + 20;
         addChild(this._levelForm);
         this._levelForm.title = CN.insertBlankChar(CN.PETWINDOW_LEVEL,1,1);
         this._wuXingForm = new FormItem2(false);
         this._wuXingForm.titleColor = 16565145;
         this._wuXingForm.contentColor = 16777215;
         this._wuXingForm.setTitleAndContentSize(35,112);
         this._wuXingForm.x = this._nameForm.x;
         this._wuXingForm.y = this._levelForm.y + 20;
         addChild(this._wuXingForm);
         this._wuXingForm.title = CN.insertBlankChar(CN.PETWINDOW_WU_XING,1,1);
         this._expLabel = BaseUtil.getLabel(CN.PETINFOWINDOW_LABEL_EXP,16565145);
         this._expLabel.adjustContent = false;
         this._expLabel.width = 44;
         this._expLabel.setPosition(this._listSkin.x + this._listSkin.width + UIConfig.BORDER_GAP,this._listSkin.y - 2);
         addChild(this._expLabel);
         this._epBar = new MBarExpF();
         this._epBar.showTitle = false;
         this._epBar.x = this._expLabel.x + this._expLabel.width - 42;
         this._epBar.y = this._expLabel.y + 3;
         this._epBar.width = 164;
         addChild(this._epBar);
         this._epBar.setData(0,0);
         this._epLine = new LineHPicF();
         this._epLine.x = this._epBar.x;
         this._epLine.y = this._epBar.y + 20;
         this._epLine.width = _contentBg.width - this._listSkin.width - UIConfig.BORDER_GAP * 3;
         addChild(this._epLine);
         this._chengZhangForm = new FormItem2(false);
         this._chengZhangForm.titleColor = 15655279;
         this._chengZhangForm.contentColor = 16777215;
         this._chengZhangForm.setTitleAndContentSize(77,112);
         this._chengZhangForm.x = this._epBar.x;
         this._chengZhangForm.y = this._epLine.y + this._epLine.height;
         addChild(this._chengZhangForm);
         this._chengZhangForm.title = CN.replaceString(CN.PETINFOWINDOW_CHENG_ZHANG_QIAN_lI_ZONG_ZHI,0);
         this._gongjiLabel = BaseUtil.getLabel(CN.PETWINDOW_GONGJIQIANLI,65280);
         this._gongjiLabel.adjustContent = false;
         this._gongjiLabel.width = 50;
         this._gongjiLabel.setPosition(this._expLabel.x,this._chengZhangForm.y + 18);
         addChild(this._gongjiLabel);
         this._gongjiBar = new MBarExpF();
         this._gongjiBar.showTitle = false;
         this._gongjiBar.x = this._gongjiLabel.x + this._gongjiLabel.width - 45;
         this._gongjiBar.y = this._gongjiLabel.y + 4;
         this._gongjiBar.width = 164;
         addChild(this._gongjiBar);
         this._gongjiBar.setData(0,0);
         this._fangyuLabel = BaseUtil.getLabel(CN.PETWINDOW_FANGYUQIANLI,65280);
         this._fangyuLabel.adjustContent = false;
         this._fangyuLabel.width = 50;
         this._fangyuLabel.setPosition(this._expLabel.x,this._gongjiLabel.y + 18);
         addChild(this._fangyuLabel);
         this._fangyuBar = new MBarExpF();
         this._fangyuBar.showTitle = false;
         this._fangyuBar.x = this._fangyuLabel.x + this._fangyuLabel.width - 45;
         this._fangyuBar.y = this._fangyuLabel.y + 4;
         this._fangyuBar.width = 164;
         addChild(this._fangyuBar);
         this._fangyuBar.setData(0,0);
         this._qingshenLabel = BaseUtil.getLabel(CN.PETWINDOW_LINGQIAOQIANLI,65280);
         this._qingshenLabel.adjustContent = false;
         this._qingshenLabel.width = 50;
         this._qingshenLabel.setPosition(this._expLabel.x,this._fangyuLabel.y + 18);
         addChild(this._qingshenLabel);
         this._qingshenBar = new MBarExpF();
         this._qingshenBar.showTitle = false;
         this._qingshenBar.x = this._qingshenLabel.x + this._qingshenLabel.width - 45;
         this._qingshenBar.y = this._qingshenLabel.y + 4;
         this._qingshenBar.width = 164;
         addChild(this._qingshenBar);
         this._qingshenBar.setData(0,0);
         this._jiantiLabel = BaseUtil.getLabel(CN.PETWINDOW_JIANSHENQIANLI,65280);
         this._jiantiLabel.adjustContent = false;
         this._jiantiLabel.width = 50;
         this._jiantiLabel.setPosition(this._expLabel.x,this._qingshenLabel.y + 18);
         addChild(this._jiantiLabel);
         this._jiantiBar = new MBarExpF();
         this._jiantiBar.showTitle = false;
         this._jiantiBar.x = this._jiantiLabel.x + this._jiantiLabel.width - 45;
         this._jiantiBar.y = this._jiantiLabel.y + 4;
         this._jiantiBar.width = 164;
         addChild(this._jiantiBar);
         this._jiantiBar.setData(0,0);
         this._barLine = new LineHPicF();
         this._barLine.x = this._epBar.x;
         this._barLine.y = this._jiantiBar.y + 20;
         this._barLine.width = this._epLine.width;
         addChild(this._barLine);
         var _loc1_:Number = this._epBar.x;
         var _loc2_:Number = this._barLine.y + 4;
         var _loc3_:int = 0;
         while(_loc3_ < 2)
         {
            _loc4_ = 0;
            while(_loc4_ < 4)
            {
               _loc5_ = new SkillCellF();
               _loc5_.x = _loc1_;
               _loc5_.y = _loc2_;
               _loc5_.floorText.visible = false;
               addChild(_loc5_);
               _loc1_ += _loc5_.width + 13;
               this._skillCells.push(_loc5_);
               _loc4_++;
            }
            _loc1_ = this._epBar.x;
            _loc2_ += 43;
            _loc3_++;
         }
         _loc1_ = this._listSkin.x + 15;
         _loc2_ = this._listSkin.y + 1;
         _loc3_ = 0;
         while(_loc3_ < CN.PET_PROP_STRS.length)
         {
            _loc6_ = new PropLabel();
            _loc6_.x = _loc1_;
            _loc6_.y = _loc2_;
            addChild(_loc6_);
            this._propLabels.push(_loc6_);
            _loc2_ += 22;
            _loc6_.setText(CN.PET_PROP_STRS[_loc3_],0,0);
            _loc3_++;
         }
      }
      
      public function set petData(param1:Object) : void
      {
         var _loc2_:TextFormat = null;
         var _loc3_:int = 0;
         var _loc4_:ItemData = null;
         var _loc5_:SkillCell = null;
         var _loc6_:SkillInfo = null;
         var _loc7_:Object = null;
         if(param1 is CocoPet)
         {
            this._petData = new PetAddValue(param1 as CocoPet);
            this._nameForm.contentText = this._petData.detailName;
            _loc2_ = this._nameForm.contentLabel.textField.defaultTextFormat;
            this._nameForm.contentLabel.color = PetAptitude.getApitudeColor(this._petData.petData.aptitude);
            this._priceForm.contentText = this._petData.price + "";
            this._levelForm.contentText = this._petData.petData.level + CN.PETINFOWINDOW_JI;
            this._wuXingForm.contentText = this._petData.petData.savvy + "";
            this._epBar.setData(this._petData.petData.expReal,this._petData.maxExp);
            this._chengZhangForm.contentText = this._petData.petData.potentialRealApAtk + this._petData.petData.potentialRealApDef + this._petData.petData.potentialRealApDex + this._petData.petData.potentialRealApStr + "";
            this._gongjiBar.setData(this._petData.petData.potentialRealApAtk,this._petData.petData.potentialTotalApAtk,this._petData.potentialApAtkTitle);
            this._fangyuBar.setData(this._petData.petData.potentialRealApDef,this._petData.petData.potentialTotalApDef,this._petData.potentialApDefTitle);
            this._qingshenBar.setData(this._petData.petData.potentialRealApDex,this._petData.petData.potentialTotalApDex,this._petData.potentialApDexTitle);
            this._jiantiBar.setData(this._petData.petData.potentialRealApStr,this._petData.petData.potentialTotalApStr,this._petData.potentialApStrTitle);
            if(this._petData.petData.equips)
            {
               _loc3_ = 0;
               while(_loc3_ < this._petData.petData.equips.length)
               {
                  _loc4_ = ItemFactory.IItem2ItemData(this._petData.petData.equips[_loc3_]);
                  this._equipPanel.getEquipByPosition(_loc4_.position).itemData = _loc4_;
                  _loc3_++;
               }
            }
            _loc3_ = 0;
            while(_loc3_ < this._skillCells.length)
            {
               _loc5_ = this._skillCells[_loc3_];
               if(Boolean(this._petData.petData.skills) && _loc3_ < this._petData.petData.skills.length)
               {
                  _loc6_ = this._petData.petData.skills[_loc3_];
                  _loc7_ = API.dataCenter.createPetSkillObject(_loc6_.id,_loc6_.skillLevel);
                  _loc7_.isStudied = false;
                  _loc5_.setCellPetValue(_loc7_);
                  _loc5_.floorText.visible = true;
               }
               else
               {
                  _loc5_.removeData();
                  _loc5_.floorText.visible = false;
               }
               _loc3_++;
            }
            this._equipPanel.barMengHuan.setData(this._petData.mengHuanDu,this._petData.totalMengHuanDu);
            PropLabel(this._propLabels[0]).setText(CN.PET_PROP_STRS[0],this._petData.hp,this._petData.hpMengHuan);
            PropLabel(this._propLabels[1]).setText(CN.PET_PROP_STRS[1],this._petData.mp,this._petData.mpMengHuan);
            PropLabel(this._propLabels[2]).setText(CN.PET_PROP_STRS[2] + "　",this._petData.attack,this._petData.attackMengHuan);
            PropLabel(this._propLabels[3]).setText(CN.PET_PROP_STRS[3] + "　",this._petData.defend,this._petData.defendMengHuan);
            PropLabel(this._propLabels[4]).setText(CN.PET_PROP_STRS[4] + "　",this._petData.baoJi,this._petData.baoJiMengHuan);
            PropLabel(this._propLabels[5]).setText(CN.PET_PROP_STRS[5] + "　",this._petData.duck,this._petData.duckMengHuan);
            PropLabel(this._propLabels[6]).setText(CN.PET_PROP_STRS[6] + "　",this._petData.attackSpeed,this._petData.attackSpeedMengHuan);
            PropLabel(this._propLabels[7]).setText(CN.PET_PROP_STRS[7] + "　",this._petData.moveSpeed,this._petData.moveSpeedMengHuan);
            this._equipPanel.icon = this._petData.petData.petSkin;
         }
      }
   }
}

import com.mxw.common.ui.UIConfig;
import com.mxw.uifl.base.controls.MGlowLabel;
import com.mxw.uifl.base.controls.MLabel;
import flash.display.Sprite;

class PropLabel extends Sprite
{
   
   private var _mengHuanLabel:MLabel;
   
   private var _valueLabel:MLabel;
   
   private var _nameLabel:MLabel;
   
   public function PropLabel()
   {
      super();
      this.createChildren();
   }
   
   private function createChildren() : void
   {
      this._nameLabel = new MGlowLabel();
      this._nameLabel.adjustContent = false;
      this._nameLabel.width = 94;
      this._nameLabel.color = UIConfig.UI_ORANGE;
      addChild(this._nameLabel);
      this._valueLabel = new MGlowLabel();
      this._valueLabel.adjustContent = false;
      this._valueLabel.width = 30;
      this._valueLabel.color = UIConfig.UI_WHITE;
      this._valueLabel.x = 94;
      addChild(this._valueLabel);
      this._mengHuanLabel = new MGlowLabel();
      this._mengHuanLabel.adjustContent = false;
      this._mengHuanLabel.width = 30;
      this._mengHuanLabel.x = 124;
      this._mengHuanLabel.color = UIConfig.UI_GREEN;
      addChild(this._mengHuanLabel);
   }
   
   public function setText(param1:String, param2:int, param3:int) : void
   {
      this._nameLabel.text = param1;
      this._valueLabel.text = param2 + "";
      this._mengHuanLabel.text = param3 + "";
   }
}
